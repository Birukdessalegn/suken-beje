const { onCall, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/**
 * Trusted callable function for accepting a shop invitation.
 * Verifies the caller's auth identity matches the invitation phone/email,
 * checks expiration, creates `shops/{shopId}/members/{uid}`, marks the
 * invitation accepted, and writes an audit log entry atomically.
 */
exports.acceptShopInvitation = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  const { shopId, invitationId, displayName } = request.data || {};
  if (!shopId || !invitationId) {
    throw new HttpsError("invalid-argument", "shopId and invitationId are required.");
  }

  const uid = request.auth.uid;
  const authPhone = request.auth.token.phone_number || null;
  const authEmail = (request.auth.token.email || "").toLowerCase() || null;

  const invRef = db.doc(`shops/${shopId}/invitations/${invitationId}`);
  const memberRef = db.doc(`shops/${shopId}/members/${uid}`);
  const auditRef = db.collection(`shops/${shopId}/audit_logs`).doc();

  await db.runTransaction(async (tx) => {
    const invSnap = await tx.get(invRef);
    if (!invSnap.exists) {
      throw new HttpsError("not-found", "Invitation not found.");
    }

    const inv = invSnap.data();
    if (inv.status !== "pending") {
      throw new HttpsError("failed-precondition", "Invitation is no longer pending.");
    }

    if (inv.expiresAt && inv.expiresAt.toMillis() < Date.now()) {
      tx.update(invRef, {
        status: "expired",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      throw new HttpsError("deadline-exceeded", "Invitation has expired.");
    }

    const phoneMatches = inv.phoneNumber && authPhone && inv.phoneNumber === authPhone;
    const emailMatches = inv.email && authEmail && inv.email.toLowerCase() === authEmail;
    if (!phoneMatches && !emailMatches) {
      throw new HttpsError(
        "permission-denied",
        "This invitation does not match your signed-in account."
      );
    }

    const now = admin.firestore.FieldValue.serverTimestamp();
    tx.set(memberRef, {
      uid,
      role: inv.role,
      isActive: true,
      displayName: displayName || request.auth.token.name || null,
      phoneNumber: authPhone,
      email: authEmail,
      invitedBy: inv.invitedBy,
      joinedAt: now,
      updatedAt: now,
    });

    tx.update(invRef, {
      status: "accepted",
      updatedAt: now,
    });

    tx.set(auditRef, {
      action: "team_invitation_accepted",
      entityType: "member",
      entityId: uid,
      actorId: uid,
      details: { role: inv.role },
      createdAt: now,
    });
  });

  return { success: true, shopId };
});
