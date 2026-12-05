import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_back_button_listener.dart';
import 'package:suken_beje/core/routing/app_routes.dart';
import 'package:suken_beje/features/authentication/presentation/screens/login_screen.dart';
import 'package:suken_beje/features/authentication/presentation/screens/invitation_join_screen.dart';
import 'package:suken_beje/features/authentication/presentation/screens/otp_verification_screen.dart';
import 'package:suken_beje/features/authentication/presentation/screens/splash_screen.dart';
import 'package:suken_beje/features/authentication/presentation/providers/biometric_lock_provider.dart';
import 'package:suken_beje/features/categories/presentation/screens/categories_screen.dart';
import 'package:suken_beje/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:suken_beje/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/barcode_scanner_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/product_detail_screen.dart';
import 'package:suken_beje/features/inventory/presentation/screens/product_form_screen.dart';
import 'package:suken_beje/features/loans/presentation/screens/lent_items_screen.dart';
import 'package:suken_beje/features/onboarding/presentation/screens/owner_profile_screen.dart';
import 'package:suken_beje/features/onboarding/presentation/screens/shop_setup_screen.dart';
import 'package:suken_beje/features/reports/presentation/screens/reports_screen.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/sales/presentation/screens/pos_screen.dart';
import 'package:suken_beje/features/sales/presentation/screens/receipt_screen.dart';
import 'package:suken_beje/features/sales/presentation/screens/sales_history_screen.dart';
import 'package:suken_beje/features/settings/presentation/screens/more_screen.dart';
import 'package:suken_beje/features/team/presentation/screens/team_screen.dart';
import 'package:suken_beje/shared/widgets/main_shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  Widget withAppBackButton(BuildContext context, Widget child) {
    return AppBackButtonListener(
      router: GoRouter.of(context),
      lockApp: () => ref.read(biometricLockProvider.notifier).lockForAppExit(),
      child: child,
    );
  }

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
        path: AppRoutes.invitationJoin,
        builder: (context, state) => const InvitationJoinScreen(),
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
            isEmailOtp: (extra['isEmailOtp'] as bool?) ?? false,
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
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) =>
            withAppBackButton(context, const ReportsScreen()),
      ),
      GoRoute(
        path: AppRoutes.expenses,
        builder: (context, state) =>
            withAppBackButton(context, const ExpensesScreen()),
      ),
      GoRoute(
        path: AppRoutes.loans,
        builder: (context, state) =>
            withAppBackButton(context, const LentItemsScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return withAppBackButton(
            context,
            MainShellScaffold(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) =>
                    withAppBackButton(context, const DashboardScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                builder: (context, state) =>
                    withAppBackButton(context, const InventoryScreen()),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) =>
                        withAppBackButton(context, const ProductFormScreen()),
                  ),
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) =>
                        withAppBackButton(context, const CategoriesScreen()),
                  ),
                  GoRoute(
                    path: 'scan',
                    builder: (context, state) => withAppBackButton(
                      context,
                      const BarcodeScannerScreen(),
                    ),
                  ),
                  GoRoute(
                    path: ':productId',
                    builder: (context, state) => withAppBackButton(
                      context,
                      ProductDetailScreen(
                        productId: state.pathParameters['productId']!,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => withAppBackButton(
                          context,
                          ProductFormScreen(
                            productId: state.pathParameters['productId'],
                          ),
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
                builder: (context, state) =>
                    withAppBackButton(context, const PosScreen()),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => withAppBackButton(
                      context,
                      const SalesHistoryScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'receipt/:saleId',
                    builder: (context, state) => withAppBackButton(
                      context,
                      ReceiptScreen(
                        saleId: state.pathParameters['saleId']!,
                        initialSale: state.extra as Sale?,
                      ),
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
                builder: (context, state) =>
                    withAppBackButton(context, const TeamScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) =>
                    withAppBackButton(context, const MoreScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
