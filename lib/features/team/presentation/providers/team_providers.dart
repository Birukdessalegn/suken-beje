import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/team/data/datasources/firestore_team_datasource.dart';
import 'package:suken_beje/features/team/data/repositories/team_repository_impl.dart';
import 'package:suken_beje/features/team/domain/entities/audit_log_entry.dart';
import 'package:suken_beje/features/team/domain/entities/shop_invitation.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';
import 'package:suken_beje/features/team/domain/repositories/team_repository.dart';

final firestoreTeamDataSourceProvider =
    Provider<FirestoreTeamDataSource>((ref) {
  return FirestoreTeamDataSource();
});

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepositoryImpl(ref.watch(firestoreTeamDataSourceProvider));
});

final canManageTeamProvider = Provider<bool>((ref) {
  final membership = ref.watch(activeMembershipProvider).valueOrNull;
  if (membership == null) return false;
  return PermissionChecker.hasPermission(
    membership.role,
    AppPermission.manageTeam,
  );
});

final shopMembersProvider = StreamProvider<List<TeamMember>>((ref) {
  final shop = ref.watch(activeShopProvider);
  if (shop == null) return Stream.value(const []);
  return ref.watch(teamRepositoryProvider).watchMembers(shop.id);
});

final shopInvitationsProvider = StreamProvider<List<ShopInvitation>>((ref) {
  final shop = ref.watch(activeShopProvider);
  final canManage = ref.watch(canManageTeamProvider);
  if (shop == null || !canManage) return Stream.value(const []);
  return ref.watch(teamRepositoryProvider).watchInvitations(shop.id);
});

final shopAuditLogsProvider = StreamProvider<List<AuditLogEntry>>((ref) {
  final shop = ref.watch(activeShopProvider);
  final canManage = ref.watch(canManageTeamProvider);
  if (shop == null || !canManage) return Stream.value(const []);
  return ref.watch(teamRepositoryProvider).watchAuditLogs(shop.id);
});

final userPendingInvitationsProvider =
    StreamProvider<List<ShopInvitation>>((ref) {
  final profile = ref.watch(currentUserProfileProvider).valueOrNull;
  if (profile == null) return Stream.value(const []);
  return ref.watch(teamRepositoryProvider).watchPendingInvitationsForUser(
        phoneNumber: profile.phoneNumber,
        email: profile.email,
      );
});

/// Per-employee completed sales count and total revenue in minor units.
class EmployeeSalesStats {
  const EmployeeSalesStats({
    required this.salesCount,
    required this.revenueMinor,
  });

  final int salesCount;
  final int revenueMinor;
}

final employeeSalesStatsProvider =
    Provider<Map<String, EmployeeSalesStats>>((ref) {
  final sales = ref.watch(shopSalesProvider).valueOrNull ?? const [];
  final Map<String, EmployeeSalesStats> map = {};
  for (final sale in sales) {
    if (sale.isRefunded) continue;
    final prev = map[sale.soldBy];
    map[sale.soldBy] = EmployeeSalesStats(
      salesCount: (prev?.salesCount ?? 0) + 1,
      revenueMinor: (prev?.revenueMinor ?? 0) + sale.totalAmountMinor,
    );
  }
  return map;
});
