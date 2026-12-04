import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/authentication/data/repositories/api_auth_repository.dart';
import 'package:suken_beje/features/authentication/domain/entities/app_user.dart';
import 'package:suken_beje/features/authentication/domain/repositories/auth_repository.dart';

final apiAuthRepositoryProvider = Provider<ApiAuthRepository>((ref) {
  return ApiAuthRepository(ref.watch(apiClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ref.watch(apiAuthRepositoryProvider);
});

/// Emits the authenticated user's UID or `null`.
final authStateProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Fetches the current [AppUser] profile whenever auth state changes.
final currentUserProfileProvider = FutureProvider<AppUser?>((ref) async {
  final uid = ref.watch(authStateProvider).valueOrNull;
  if (uid == null) return null;
  return ref.watch(authRepositoryProvider).getUserProfile(uid);
});
