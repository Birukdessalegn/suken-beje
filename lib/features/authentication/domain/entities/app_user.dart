import 'package:equatable/equatable.dart';

/// Domain entity representing an authenticated Suken Beje user.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.fullName,
    this.phoneNumber,
    this.email,
    this.activeShopId,
    this.preferredLocale = 'en',
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String? phoneNumber;
  final String? email;
  final String? activeShopId;
  final String preferredLocale;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasCompletedProfile => fullName.trim().isNotEmpty;

  AppUser copyWith({
    String? fullName,
    String? phoneNumber,
    String? email,
    String? activeShopId,
    String? preferredLocale,
    DateTime? updatedAt,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      activeShopId: activeShopId ?? this.activeShopId,
      preferredLocale: preferredLocale ?? this.preferredLocale,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        fullName,
        phoneNumber,
        email,
        activeShopId,
        preferredLocale,
        createdAt,
        updatedAt,
      ];
}
