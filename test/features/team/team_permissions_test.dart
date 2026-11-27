import 'package:flutter_test/flutter_test.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';

void main() {
  group('PermissionChecker', () {
    test('owner has full team, inventory, sales, and profit permissions', () {
      expect(
        PermissionChecker.hasPermission(
            ShopRole.owner, AppPermission.manageTeam),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.owner,
          AppPermission.viewProfitReports,
        ),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.owner,
          AppPermission.viewCostPrices,
        ),
        isTrue,
      );
    });

    test(
        'salesPerson can create sales but cannot view cost prices or manage team',
        () {
      expect(
        PermissionChecker.hasPermission(
          ShopRole.salesPerson,
          AppPermission.createSale,
        ),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.salesPerson,
          AppPermission.viewCostPrices,
        ),
        isFalse,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.salesPerson,
          AppPermission.manageTeam,
        ),
        isFalse,
      );
    });

    test(
        'inventoryManager can manage inventory and view cost prices but not team',
        () {
      expect(
        PermissionChecker.hasPermission(
          ShopRole.inventoryManager,
          AppPermission.manageInventory,
        ),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.inventoryManager,
          AppPermission.viewCostPrices,
        ),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.inventoryManager,
          AppPermission.manageTeam,
        ),
        isFalse,
      );
    });
  });
}
