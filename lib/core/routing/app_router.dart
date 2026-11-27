import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/features/authentication/presentation/screens/login_screen.dart';
import 'package:suken_beje/features/authentication/presentation/screens/otp_verification_screen.dart';
import 'package:suken_beje/features/authentication/presentation/screens/splash_screen.dart';
import 'package:suken_beje/features/categories/presentation/screens/categories_screen.dart';
import 'package:suken_beje/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/barcode_scanner_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/product_detail_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/product_form_screen.dart';
import 'package:suken_beje/features/onboarding/presentation/screens/owner_profile_screen.dart';
import 'package:suken_beje/features/onboarding/presentation/screens/shop_setup_screen.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/screens/pos_screen.dart';
import 'package:suken_beje/features/sales/presentation/screens/receipt_screen.dart';
import 'package:suken_beje/features/sales/presentation/screens/sales_history_screen.dart';
import 'package:suken_beje/features/settings/presentation/screens/more_screen.dart';
import 'package:suken_beje/generated/app_localizations.dart';
import 'package:suken_beje/shared/widgets/main_shell_scaffold.dart';
import 'package:suken_beje/shared/widgets/state_widgets.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpVerificationScreen(
            phoneNumber: (extra['phoneNumber'] as String?) ?? '',
            verificationId: (extra['verificationId'] as String?) ?? '',
            resendToken: extra['resendToken'] as int?,
            isLinking: (extra['isLinking'] as bool?) ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.onboardingProfile,
        builder: (context, state) => const OwnerProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingShop,
        builder: (context, state) => const ShopSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.addShop,
        builder: (context, state) => const ShopSetupScreen(
          isAddingAdditionalShop: true,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                builder: (context, state) => const InventoryScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => const ProductFormScreen(),
                  ),
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'scan',
                    builder: (context, state) => const BarcodeScannerScreen(),
                  ),
                  GoRoute(
                    path: ':productId',
                    builder: (context, state) => ProductDetailScreen(
                      productId: state.pathParameters['productId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => ProductFormScreen(
                          productId: state.pathParameters['productId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sales,
                builder: (context, state) => const PosScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const SalesHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'receipt/:saleId',
                    builder: (context, state) => ReceiptScreen(
                      saleId: state.pathParameters['saleId']!,
                      initialSale: state.extra as Sale?,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.team,
                builder: (context, state) => _MilestonePlaceholderScreen(
                  titleBuilder: (l10n) => l10n.navTeam,
                  icon: Icons.groups_outlined,
                  milestoneLabel: 'Milestone 4: Team Management & Permissions',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _MilestonePlaceholderScreen extends StatelessWidget {
  const _MilestonePlaceholderScreen({
    required this.titleBuilder,
    required this.icon,
    required this.milestoneLabel,
  });

  final String Function(AppLocalizations l10n) titleBuilder;
  final IconData icon;
  final String milestoneLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleBuilder(l10n))),
      body: EmptyStateWidget(
        title: titleBuilder(l10n),
        subtitle: '${l10n.comingSoonMilestone}\n($milestoneLabel)',
        icon: icon,
      ),
    );
  }
}
