/// Roles available within a Suken Beje shop.
enum ShopRole {
  owner('owner', 'Owner'),
  salesPerson('sales_person', 'Sales Person'),
  inventoryManager('inventory_manager', 'Inventory Manager');

  const ShopRole(this.value, this.displayName);

  final String value;
  final String displayName;

  static ShopRole fromString(String value) {
    return ShopRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => ShopRole.salesPerson,
    );
  }
}

/// Granular permissions checked across the app.
enum AppPermission {
  manageShopSettings,
  manageSubscriptions,
  manageTeam,
  viewCostPrices,
  viewProfitReports,
  manageInventory,
  viewInventoryReports,
  createSale,
  viewAllSales,
  manageExpenses,
}

/// Evaluates role-based permissions for a shop member.
abstract final class PermissionChecker {
  static const Map<ShopRole, Set<AppPermission>> _rolePermissions = {
    ShopRole.owner: {
      AppPermission.manageShopSettings,
      AppPermission.manageSubscriptions,
      AppPermission.manageTeam,
      AppPermission.viewCostPrices,
      AppPermission.viewProfitReports,
      AppPermission.manageInventory,
      AppPermission.viewInventoryReports,
      AppPermission.createSale,
      AppPermission.viewAllSales,
      AppPermission.manageExpenses,
    },
    ShopRole.salesPerson: {
      AppPermission.createSale,
    },
    ShopRole.inventoryManager: {
      AppPermission.viewCostPrices,
      AppPermission.manageInventory,
      AppPermission.viewInventoryReports,
    },
  };

  static bool hasPermission(ShopRole role, AppPermission permission) {
    return _rolePermissions[role]?.contains(permission) ?? false;
  }
}
