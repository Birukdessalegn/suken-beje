import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/theme/app_design_tokens.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/dashboard/presentation/widgets/metric_card.dart';
import 'package:suken_beje/features/dashboard/presentation/widgets/weekly_sales_chart.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense.dart';
import 'package:suken_beje/features/expenses/presentation/providers/expense_providers.dart';
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:suken_beje/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:suken_beje/features/notifications/presentation/widgets/notifications_sheet.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/responsive_container.dart';
import 'package:suken_beje/shared/widgets/suken_logo.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _showThisWeek = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userProfile = ref.watch(currentUserProfileProvider).valueOrNull;
    final activeShop = ref.watch(activeShopProvider);
    final shops = ref.watch(userShopsProvider).valueOrNull ?? const <Shop>[];
    final products = ref.watch(shopProductsProvider).valueOrNull ?? const [];
    final sales = ref.watch(shopSalesProvider).valueOrNull ?? const <Sale>[];
    final expenses =
        ref.watch(shopExpensesProvider).valueOrNull ?? const <Expense>[];
    final canViewProfit = ref.watch(canViewProfitProvider);
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);
    final localeCode = Localizations.localeOf(context).languageCode;

    final ownerName = (userProfile?.fullName.isNotEmpty ?? false)
        ? userProfile!.fullName.split(' ').first
        : 'Owner';

    final realStockValueMinor = products.fold<int>(
      0,
      (sum, p) => sum + p.totalSellingValueMinor,
    );
    final realLowStockCount = products.where((p) => p.isLowStock).length;

    final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());
    final completedSales = sales.where((s) => !s.isRefunded).toList();
    final todaySales = completedSales.where((s) {
      final t = DateTimeUtils.toAddisAbaba(s.createdAt);
      return t.year == nowAddis.year &&
          t.month == nowAddis.month &&
          t.day == nowAddis.day;
    }).toList();
    final todayRevenueMinor = todaySales.fold<int>(
      0,
      (sum, s) => sum + s.totalAmountMinor,
    );
    final todayGrossProfitMinor = todaySales.fold<int>(
      0,
      (sum, s) => sum + s.grossProfitMinor,
    );
    final todayExpensesMinor = expenses.where((e) {
      final t = DateTimeUtils.toAddisAbaba(e.incurredAt);
      return t.year == nowAddis.year &&
          t.month == nowAddis.month &&
          t.day == nowAddis.day;
    }).fold<int>(0, (sum, e) => sum + e.amountMinor);
    final todayNetProfitMinor = todayGrossProfitMinor - todayExpensesMinor;
    final todayProductsSold = todaySales.fold<double>(
      0,
      (sum, s) => sum + s.items.fold<double>(0, (iSum, i) => iSum + i.quantity),
    );

    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final metricCards = [
      MetricCard(
        title: l10n.todaysSales,
        value: CurrencyFormatter.formatEtb(
          todayRevenueMinor,
          currencyLabel: l10n.currencyEtb,
        ),
        icon: Icons.shopping_cart_outlined,
        backgroundColor: const Color(0xFFF3EEFF),
        iconCircleColor: AppColors.primaryPurple,
        sparklineColor: const Color(0xFFB5A1EB),
        sparklinePoints: _sparklineFromDaily(
          _computeWeeklySalesEtb(completedSales, thisWeek: true),
        ),
      ),
      MetricCard(
        title: l10n.netProfit,
        value: canViewProfit
            ? CurrencyFormatter.formatEtb(
                todayNetProfitMinor,
                currencyLabel: l10n.currencyEtb,
              )
            : '••••',
        icon: Icons.monetization_on_outlined,
        backgroundColor: const Color(0xFFFDF6E3),
        iconCircleColor: AppColors.champagneGold,
        iconColor: AppColors.textDarkNavy,
        sparklineColor: const Color(0xFFE7CA86),
        sparklinePoints: const [0.45, 0.7, 0.65, 0.95],
      ),
      MetricCard(
        title: l10n.productsSold,
        value: todayProductsSold % 1 == 0
            ? todayProductsSold.toInt().toString()
            : todayProductsSold.toStringAsFixed(1),
        icon: Icons.inventory_2_outlined,
        backgroundColor: const Color(0xFFEBF9F1),
        iconCircleColor: AppColors.positiveGreen,
        sparklineColor: const Color(0xFF9ADBB9),
        sparklinePoints: const [0.5, 0.6, 0.8, 0.9],
      ),
      MetricCard(
        title: l10n.stockValue,
        value: CurrencyFormatter.formatEtb(
          products.isEmpty ? 0 : realStockValueMinor,
          currencyLabel: l10n.currencyEtb,
        ),
        icon: Icons.warehouse_outlined,
        backgroundColor: const Color(0xFFF2EFFA),
        iconCircleColor: AppColors.secondaryPurple,
        sparklineColor: const Color(0xFFB9A8E3),
        sparklinePoints: const [0.6, 0.55, 0.75, 0.85],
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: RefreshIndicator(
        color: AppColors.primaryPurple,
        onRefresh: () async {
          ref.invalidate(userShopsProvider);
          ref.invalidate(activeMembershipProvider);
          ref.invalidate(shopProductsProvider);
          ref.invalidate(shopSalesProvider);
          ref.invalidate(shopExpensesProvider);
          await Future<void>.delayed(const Duration(milliseconds: 450));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Curved Purple Gradient Brand Header
            ClipPath(
              clipper: _CurvedHeaderClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                ),
                child: SafeArea(
                  bottom: false,
                  child: ResponsiveContainer(
                    maxWidth: 960,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.md,
                        AppSpacing.xl,
                        36,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SukenLogo(size: 54, inverted: true),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appNameAmharic,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const Text(
                                  'Suken Beje',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  l10n.appTagline,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.champagneGold
                                        .withValues(alpha: 0.95),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    NotificationsSheet.show(context),
                                icon: Badge(
                                  isLabelVisible: unreadNotifications > 0,
                                  label: Text(
                                    unreadNotifications > 9
                                        ? '9+'
                                        : '$unreadNotifications',
                                  ),
                                  backgroundColor: AppColors.champagneGold,
                                  textColor: AppColors.textDarkNavy,
                                  child: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              InkWell(
                                onTap: () => _showShopSwitcher(
                                  context,
                                  shops,
                                  activeShop,
                                  localeCode,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        activeShop?.shopType.icon ??
                                            Icons.storefront_rounded,
                                        size: 15,
                                        color: AppColors.primaryPurple,
                                      ),
                                      const SizedBox(width: 6),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 110),
                                        child: Text(
                                          activeShop?.name ?? 'My Shop',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDarkNavy,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 17,
                                        color: AppColors.textDarkNavy,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Body Content on Pure White
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              child: ResponsiveContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Greeting
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.helloGreeting(ownerName)} 👋',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activeShop?.shopType
                                  .localizedName(localeCode) ??
                              '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // 2x2 Soft-Tinted Metric Cards
                    if (isWide)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < metricCards.length; i++) ...[
                              Expanded(child: metricCards[i]),
                              if (i < metricCards.length - 1)
                                const SizedBox(width: AppSpacing.md),
                            ],
                          ],
                        ),
                      )
                    else ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: metricCards[0]),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: metricCards[1]),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: metricCards[2]),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: metricCards[3]),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.xl),

                    // Sales Trend Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.bar_chart_rounded,
                                color: AppColors.primaryPurple,
                                size: 22,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.weeklySalesTrend,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              InkWell(
                                onTap: () => setState(
                                  () => _showThisWeek = !_showThisWeek,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLightPurple,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _showThisWeek
                                            ? l10n.thisWeek
                                            : l10n.lastWeek,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryPurple,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: AppColors.primaryPurple,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          WeeklySalesChart(
                            dailySalesEtb: _computeWeeklySalesEtb(
                              completedSales,
                              thisWeek: _showThisWeek,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Low-stock Warning Banner
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF6E2),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color:
                              AppColors.warningOrange.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warningOrange,
                            size: 28,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.lowStockAlertTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDarkNavy,
                                  ),
                                ),
                                Text(
                                  l10n.lowStockAlertSubtitle(realLowStockCount),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: () => context.go(AppRoutes.inventory),
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              backgroundColor: AppColors.surfaceWhite,
                              side: const BorderSide(
                                color: AppColors.borderLight,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                            ),
                            child: Text(
                              '${l10n.viewDetails} →',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDarkNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Best-Selling Products & Recent Sales
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildBestSellingSection(
                              context,
                              l10n,
                              completedSales,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: _buildRecentSalesSection(context, l10n),
                          ),
                        ],
                      )
                    else ...[
                      _buildBestSellingSection(context, l10n, completedSales),
                      const SizedBox(height: AppSpacing.lg),
                      _buildRecentSalesSection(context, l10n),
                    ],

                    const SizedBox(height: AppSpacing.xl),

                    // Quick Actions Pill Row
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionPill(
                            icon: Icons.shopping_cart_outlined,
                            label: l10n.newSale,
                            isPrimary: true,
                            onTap: () => context.go(AppRoutes.sales),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _QuickActionPill(
                            icon: Icons.add_box_outlined,
                            label: l10n.addProduct,
                            onTap: () => context.push(AppRoutes.inventoryAdd),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _QuickActionPill(
                            icon: Icons.bar_chart_rounded,
                            label: l10n.viewReports,
                            onTap: () => context.push(AppRoutes.reports),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  List<double> _sparklineFromDaily(List<double> daily) {
    final hasNonZero = daily.any((v) => v > 0);
    if (!hasNonZero) return const [0.4, 0.65, 0.55, 0.95];
    return daily.take(4).toList();
  }

  List<double> _computeWeeklySalesEtb(
    List<Sale> completedSales, {
    required bool thisWeek,
  }) {
    final nowAddis = DateTimeUtils.toAddisAbaba(DateTimeUtils.nowUtc());
    final daysFromMonday = nowAddis.weekday - 1;
    final startOfThisWeek = DateTime(
      nowAddis.year,
      nowAddis.month,
      nowAddis.day - daysFromMonday,
    );
    final start = thisWeek
        ? startOfThisWeek
        : startOfThisWeek.subtract(const Duration(days: 7));
    final end = start.add(const Duration(days: 7));

    final totals = List<double>.filled(7, 0);
    for (final sale in completedSales) {
      final t = DateTimeUtils.toAddisAbaba(sale.createdAt);
      final localDate = DateTime(t.year, t.month, t.day);
      if (!localDate.isBefore(start) && localDate.isBefore(end)) {
        final idx = localDate.difference(start).inDays;
        if (idx >= 0 && idx < 7) {
          totals[idx] += CurrencyFormatter.toMajorUnits(sale.totalAmountMinor);
        }
      }
    }
    return totals;
  }

  Widget _buildBestSellingSection(
    BuildContext context,
    AppLocalizations l10n,
    List<Sale> completedSales,
  ) {
    final Map<String, ({String name, double qty, int revenueMinor})> agg = {};
    for (final sale in completedSales) {
      for (final item in sale.items) {
        final existing = agg[item.productId];
        agg[item.productId] = (
          name: item.productName,
          qty: (existing?.qty ?? 0) + item.quantity,
          revenueMinor: (existing?.revenueMinor ?? 0) + item.lineRevenueMinor,
        );
      }
    }
    final topItems = agg.values.toList()
      ..sort((a, b) => b.revenueMinor.compareTo(a.revenueMinor));
    final displayItems = topItems.take(3).toList();

    return _SectionCard(
      title: l10n.bestSellingProducts,
      icon: Icons.star_rounded,
      iconColor: AppColors.champagneGold,
      actionLabel: l10n.viewDetails,
      onActionTap: () => context.go(AppRoutes.inventory),
      items: displayItems.isEmpty
          ? [
              (
                l10n.noSalesYet,
                l10n.newSale,
                CurrencyFormatter.formatEtb(
                  0,
                  currencyLabel: l10n.currencyEtb,
                ),
              ),
            ]
          : displayItems
              .map(
                (e) => (
                  e.name,
                  '${e.qty % 1 == 0 ? e.qty.toInt() : e.qty.toStringAsFixed(1)} sold',
                  CurrencyFormatter.formatEtb(
                    e.revenueMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _buildRecentSalesSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final sales = ref.watch(visibleSalesProvider).take(3).toList();
    return _SectionCard(
      title: l10n.recentTransactions,
      icon: Icons.history_rounded,
      iconColor: AppColors.primaryPurple,
      actionLabel: l10n.viewDetails,
      onActionTap: () => context.push(AppRoutes.salesHistory),
      items: sales.isEmpty
          ? [
              (
                l10n.noSalesYet,
                l10n.newSale,
                CurrencyFormatter.formatEtb(
                  0,
                  currencyLabel: l10n.currencyEtb,
                ),
              ),
            ]
          : sales
              .map(
                (s) => (
                  '${l10n.receiptNumberLabel}${s.receiptNumber}',
                  '${s.paymentMethod.displayName} • ${DateTimeUtils.formatAddisAbaba(s.createdAt, pattern: 'h:mm a')}',
                  CurrencyFormatter.formatEtb(
                    s.totalAmountMinor,
                    currencyLabel: l10n.currencyEtb,
                  ),
                ),
              )
              .toList(),
    );
  }

  void _showShopSwitcher(
    BuildContext context,
    List<Shop> shops,
    Shop? activeShop,
    String localeCode,
  ) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.switchShop,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                ...shops.map((shop) {
                  final isSelected = shop.id == activeShop?.id;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isSelected
                          ? AppColors.primaryPurple
                          : AppColors.surfaceLightPurple,
                      child: Icon(
                        shop.shopType.icon,
                        color:
                            isSelected ? Colors.white : AppColors.primaryPurple,
                      ),
                    ),
                    title: Text(
                      shop.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(shop.shopType.localizedName(localeCode)),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryPurple,
                          )
                        : null,
                    onTap: () async {
                      await ref
                          .read(activeShopIdProvider.notifier)
                          .selectShop(shop.id);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  );
                }),
                const Divider(height: 24),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.push(AppRoutes.addShop);
                  },
                  icon: const Icon(Icons.add_business_outlined),
                  label: Text(l10n.addNewShop),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 22)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 14,
        size.width,
        size.height - 22,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          gradient: isPrimary ? AppColors.brandGradient : null,
          color: isPrimary ? null : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: isPrimary ? null : Border.all(color: AppColors.borderLight),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isPrimary ? Colors.white : AppColors.primaryPurple,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isPrimary ? Colors.white : AppColors.textDarkNavy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.actionLabel,
    required this.onActionTap,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String actionLabel;
  final VoidCallback onActionTap;
  final List<(String title, String subtitle, String trailing)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14.5,
                      ),
                ),
              ),
              InkWell(
                onTap: onActionTap,
                child: Text(
                  '$actionLabel →',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryPurple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < items.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                            color: AppColors.textDarkNavy,
                          ),
                        ),
                        Text(
                          items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLightPurple,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      items[i].$3,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i < items.length - 1)
              const Divider(height: 1, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }
}
