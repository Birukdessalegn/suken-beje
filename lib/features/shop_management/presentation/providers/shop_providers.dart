import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/shop_management/data/datasources/firestore_shop_datasource.dart';
import 'package:suken_beje/features/shop_management/data/repositories/shop_repository_impl.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/repositories/shop_repository.dart';

final firestoreShopDataSourceProvider = Provider<FirestoreShopDataSource>((ref) {
  return FirestoreShopDataSource();
});

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepositoryImpl(ref.watch(firestoreShopDataSourceProvider));
});

/// All shops accessible by the signed-in user.
final userShopsProvider = FutureProvider<List<Shop>>((ref) async {
  final uid = ref.watch(authStateProvider).valueOrNull;
  if (uid == null) return const [];
  return ref.watch(shopRepositoryProvider).getUserShops(uid);
});

/// Selected shop ID persisted locally and synced with Firestore user profile.
class ActiveShopIdNotifier extends StateNotifier<String?> {
  ActiveShopIdNotifier(this._ref)
      : super(
          _ref
              .read(sharedPreferencesProvider)
              .getString(AppConstants.prefSelectedShopId),
        );

  final Ref _ref;

  Future<void> selectShop(String shopId) async {
    state = shopId;
    await _ref
        .read(sharedPreferencesProvider)
        .setString(AppConstants.prefSelectedShopId, shopId);

    final uid = _ref.read(authRepositoryProvider).currentUid;
    if (uid != null) {
      await _ref.read(authRepositoryProvider).updateActiveShop(uid, shopId);
    }
  }

  Future<void> clear() async {
    state = null;
    await _ref
        .read(sharedPreferencesProvider)
        .remove(AppConstants.prefSelectedShopId);
  }
}

final activeShopIdProvider =
    StateNotifierProvider<ActiveShopIdNotifier, String?>((ref) {
  return ActiveShopIdNotifier(ref);
});

/// Currently active [Shop] object resolved from [userShopsProvider].
final activeShopProvider = Provider<Shop?>((ref) {
  final shops = ref.watch(userShopsProvider).valueOrNull ?? const [];
  if (shops.isEmpty) return null;

  final selectedId = ref.watch(activeShopIdProvider);
  if (selectedId != null) {
    final match = shops.where((s) => s.id == selectedId);
    if (match.isNotEmpty) return match.first;
  }

  final profileShopId =
      ref.watch(currentUserProfileProvider).valueOrNull?.activeShopId;
  if (profileShopId != null) {
    final match = shops.where((s) => s.id == profileShopId);
    if (match.isNotEmpty) return match.first;
  }

  return shops.first;
});

/// Membership (including role) of the current user in the active shop.
final activeMembershipProvider = FutureProvider<ShopMember?>((ref) async {
  final uid = ref.watch(authStateProvider).valueOrNull;
  final shop = ref.watch(activeShopProvider);
  if (uid == null || shop == null) return null;
  return ref.watch(shopRepositoryProvider).getMembership(
        shopId: shop.id,
        uid: uid,
      );
});
