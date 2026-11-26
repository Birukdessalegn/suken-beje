import 'package:flutter_test/flutter_test.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/ethiopian_phone_utils.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats whole minor units without unnecessary decimals', () {
      expect(CurrencyFormatter.formatEtb(150000), '1,500 ETB');
    });

    test('formats fractional minor units with 2 decimals', () {
      expect(CurrencyFormatter.formatEtb(150050), '1,500.50 ETB');
      expect(CurrencyFormatter.formatEtb(-25075), '-250.75 ETB');
    });

    test('converts between major and minor units accurately', () {
      expect(CurrencyFormatter.toMinorUnits(12.34), 1234);
      expect(CurrencyFormatter.toMajorUnits(1234), 12.34);
    });
  });

  group('EthiopianPhoneUtils', () {
    test('normalizes valid Ethiopian mobile numbers to +251 format', () {
      expect(EthiopianPhoneUtils.normalize('0911234567'), '+251911234567');
      expect(EthiopianPhoneUtils.normalize('911234567'), '+251911234567');
      expect(EthiopianPhoneUtils.normalize('+251911234567'), '+251911234567');
      expect(EthiopianPhoneUtils.normalize('251712345678'), '+251712345678');
      expect(EthiopianPhoneUtils.normalize('0712 345 678'), '+251712345678');
    });

    test('rejects invalid phone numbers', () {
      expect(EthiopianPhoneUtils.normalize('0811234567'), isNull);
      expect(EthiopianPhoneUtils.normalize('9112345'), isNull);
      expect(EthiopianPhoneUtils.isValid('abc'), isFalse);
    });
  });

  group('ShopTypeConfig', () {
    test('provides valid template configuration for all 8 shop types', () {
      expect(ShopType.values.length, 8);
      for (final type in ShopType.values) {
        final template = ShopTypeConfig.getTemplate(type);
        expect(template.defaultCategories, isNotEmpty);
        expect(template.suggestedUnits, isNotEmpty);
        expect(template.relevantAttributes, isNotEmpty);
        expect(template.dashboardWidgets, isNotEmpty);
        expect(template.defaultLowStockThreshold, greaterThan(0));
      }
    });
  });

  group('PermissionChecker', () {
    test('enforces role-based permissions accurately', () {
      expect(
        PermissionChecker.hasPermission(
          ShopRole.owner,
          AppPermission.manageTeam,
        ),
        isTrue,
      );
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
          ShopRole.inventoryManager,
          AppPermission.manageInventory,
        ),
        isTrue,
      );
      expect(
        PermissionChecker.hasPermission(
          ShopRole.inventoryManager,
          AppPermission.manageShopSettings,
        ),
        isFalse,
      );
    });
  });
}
