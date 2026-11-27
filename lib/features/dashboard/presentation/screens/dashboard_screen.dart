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
import 'package:suken_beje/features/inventory/presentation/providers/inventory_providers.dart';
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
    final canViewProfit = ref.watch(canViewProfitProvider);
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
        icon: Icons.payments_outlined,
        accentGold: true,
      ),
      MetricCard(
        title: l10n.netProfit,
        value: canViewProfit
            ? CurrencyFormatter.formatEtb(
                todayGrossProfitMinor,
                currencyLabel: l10n.currencyEtb,
              )
            : '••••',
        icon: Icons.trending_up_rounded,
        iconColor: AppColors.positiveGreen,
        iconBgColor: AppColors.positiveGreenBg,
        valueColor: AppColors.positiveGreen,
      ),
      MetricCard(
        title: l10n.productsSold,
        value: todayProductsSold % 1 == 0
            ? todayProductsSold.toInt().toString()
            : todayProductsSold.toStringAsFixed(1),
        icon: Icons.shopping_bag_outlined,
      ),
      MetricCard(
        title: l10n.stockValue,
        value: CurrencyFormatter.formatEtb(
          products.isEmpty ? 0 : realStockValueMinor,
          currencyLabel: l10n.currencyEtb,
        ),
        icon: Icons.inventory_2_outlined,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxxl,
          ),
          child: ResponsiveContainer(
            maxWidth: 960,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Elegant Shop Header
                Row(
                  children: [
                    const SukenLogo(size: 46),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: InkWell(
                        onTap: () => _showShopSwitcher(
                          context,
                          shops,
                          activeShop,
                          localeCode,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.helloGreeting(ownerName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    activeShop?.name ?? 'My Shop',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: AppColors.primaryPurple,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.comingSoonMilestone)),
                        );
                      },
                      icon: const Icon(Icons.notifications_outlined),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceWhite,
                        foregroundColor: AppColors.textDarkNavy,
                        side: const BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),

                // 4 Financial Metric Cards (overflow-proof intrinsic rows)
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

                const SizedBox(height: AppSpacing.xxl),

                // Quick Actions
                SectionHeader(title: l10n.quickActions),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.point_of_sale_rounded,
                        label: l10n.newSale,
                        isPrimary: true,
                        onTap: () => context.go(AppRoutes.sales),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.add_box_outlined,
                        label: l10n.addProduct,
                        onTap: () => context.push(AppRoutes.inventoryAdd),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.bar_chart_rounded,
                        label: l10n.viewReports,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.comingSoonMilestone)),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                // Weekly Sales Analytics Card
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
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.weeklySalesTrend,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SegmentedButton<bool>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: true,
                                label: Text(
                                  l10n.thisWeek,
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                              ButtonSegment(
                                value: false,
                                label: Text(
                                  l10n.lastWeek,
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                            ],
                            selected: {_showThisWeek},
                            onSelectionChanged: (s) {
                              setState(() => _showThisWeek = s.first);
                            },
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: realLowStockCount > 0
                          ? AppColors.warningOrange.withValues(alpha: 0.5)
                          : AppColors.borderLight,
                    ),
                    boxShadow: AppShadows.card,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.warningOrangeBg,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.warningOrange,
                        ),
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
                      TextButton(
                        onPressed: () => context.go(AppRoutes.inventory),
                        child: Text(
                          l10n.viewDetails,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xxl),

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
                  const SizedBox(height: AppSpacing.xl),
                  _buildRecentSalesSection(context, l10n),
                ],
              ],
            ),
          ),
        ),
      ),
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.bestSellingProducts),
        const SizedBox(height: AppSpacing.sm),
        _DashboardListCard(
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
        ),
      ],
    );
  }

  Widget _buildRecentSalesSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final sales = ref.watch(visibleSalesProvider).take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.recentTransactions,
          actionLabel: l10n.viewDetails,
          onActionTap: () => context.push(AppRoutes.salesHistory),
        ),
        const SizedBox(height: AppSpacing.sm),
        _DashboardListCard(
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
        ),
      ],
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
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
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryPurple : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border:
              isPrimary ? null : Border.all(color: AppColors.borderLight),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isPrimary ? AppColors.champagneGold : AppColors.primaryPurple,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : AppColors.textDarkNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardListCard extends StatelessWidget {
  const _DashboardListCard({required this.items});

  final List<(String title, String subtitle, String trailing)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              title: Text(
                items[i].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                ),
              ),
              subtitle: Text(
                items[i].$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5),
              ),
              trailing: Text(
                items[i].$3,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDarkNavy,
                ),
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
