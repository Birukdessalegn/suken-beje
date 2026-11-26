import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/core/theme/app_colors.dart';
import 'package:suken_beje/core/utils/currency_formatter.dart';
import 'package:suken_beje/features/authentication/presentation/providers/auth_providers.dart';
import 'package:suken_beje/features/dashboard/presentation/widgets/metric_card.dart';
import 'package:suken_beje/features/dashboard/presentation/widgets/weekly_sales_chart.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final userProfile = ref.watch(currentUserProfileProvider).valueOrNull;
    final activeShop = ref.watch(activeShopProvider);
    final shops = ref.watch(userShopsProvider).valueOrNull ?? const <Shop>[];
    final localeCode = Localizations.localeOf(context).languageCode;

    final ownerName = (userProfile?.fullName.isNotEmpty ?? false)
        ? userProfile!.fullName.split(' ').first
        : 'Owner';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        activeShop?.shopType.icon ?? Icons.storefront_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _showShopSwitcher(
                          context,
                          ref,
                          shops,
                          activeShop,
                          localeCode,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    activeShop?.name ?? 'My Shop',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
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
                            Text(
                              '${l10n.helloGreeting(ownerName)} • ${activeShop?.shopType.localizedName(localeCode) ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.comingSoonMilestone)),
                        );
                      },
                      icon: const Icon(Icons.notifications_outlined),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceWhite,
                        side: const BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Clearly labeled Sample Data Banner (Milestone 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightPurple,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primaryPurple.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.science_outlined,
                        size: 18,
                        color: AppColors.primaryPurple,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.sampleDataBanner,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryPurpleDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4 Metric Cards
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.32,
                children: [
                  MetricCard(
                    title: l10n.todaysSales,
                    value: CurrencyFormatter.formatEtb(
                      1245000,
                      currencyLabel: l10n.currencyEtb,
                    ),
                    icon: Icons.payments_outlined,
                    badgeText: 'Sample',
                  ),
                  MetricCard(
                    title: l10n.netProfit,
                    value: CurrencyFormatter.formatEtb(
                      328000,
                      currencyLabel: l10n.currencyEtb,
                    ),
                    icon: Icons.trending_up_rounded,
                    iconColor: AppColors.positiveGreen,
                    iconBgColor: AppColors.positiveGreenBg,
                    valueColor: AppColors.positiveGreen,
                    badgeText: 'Sample',
                  ),
                  MetricCard(
                    title: l10n.productsSold,
                    value: '42',
                    icon: Icons.shopping_bag_outlined,
                  ),
                  MetricCard(
                    title: l10n.stockValue,
                    value: CurrencyFormatter.formatEtb(
                      18500000,
                      currencyLabel: l10n.currencyEtb,
                    ),
                    icon: Icons.inventory_2_outlined,
                  ),
                ],
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quickActions,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.point_of_sale_rounded,
                            label: l10n.newSale,
                            isPrimary: true,
                            onTap: () => context.go(AppRoutes.sales),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.add_box_outlined,
                            label: l10n.addProduct,
                            onTap: () => context.go(AppRoutes.inventory),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.bar_chart_rounded,
                            label: l10n.reports,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.comingSoonMilestone),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Weekly Sales Trend Chart
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.weeklySalesTrend,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            l10n.currencyEtb,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const WeeklySalesChart(
                        dailySalesEtb: [
                          8400,
                          11200,
                          9500,
                          14300,
                          12800,
                          16900,
                          12450,
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Low-stock warning banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warningOrangeBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warningOrange,
                      ),
                      const SizedBox(width: 12),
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
                              l10n.lowStockAlertSubtitle(4),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.warningOrange,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Best-Selling & Recent Transactions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.bestSellingProducts,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    _SampleListCard(
                      items: [
                        (
                          'Sample Item A',
                          '14 sold',
                          CurrencyFormatter.formatEtb(420000, currencyLabel: l10n.currencyEtb),
                        ),
                        (
                          'Sample Item B',
                          '9 sold',
                          CurrencyFormatter.formatEtb(270000, currencyLabel: l10n.currencyEtb),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.recentTransactions,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    _SampleListCard(
                      items: [
                        (
                          'Sale #SAMPLE-104',
                          'Telebirr • Today 11:15 AM',
                          CurrencyFormatter.formatEtb(185000, currencyLabel: l10n.currencyEtb),
                        ),
                        (
                          'Sale #SAMPLE-103',
                          'Cash • Today 10:40 AM',
                          CurrencyFormatter.formatEtb(95000, currencyLabel: l10n.currencyEtb),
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
    );
  }

  void _showShopSwitcher(
    BuildContext context,
    WidgetRef ref,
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
                const SizedBox(height: 12),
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

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryPurple : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: isPrimary
              ? null
              : Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isPrimary ? Colors.white : AppColors.primaryPurple,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isPrimary ? Colors.white : AppColors.textDarkNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleListCard extends StatelessWidget {
  const _SampleListCard({required this.items});

  final List<(String title, String subtitle, String trailing)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              title: Text(
                items[i].$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(items[i].$2),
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
