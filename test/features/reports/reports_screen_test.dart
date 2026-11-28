import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/reports/presentation/providers/reports_providers.dart';
import 'package:suken_beje/features/reports/presentation/screens/reports_screen.dart';
import 'package:suken_beje/features/sales/presentation/providers/sales_providers.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  testWidgets('ReportsScreen hides profit summary when user lacks permission',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          canViewProfitProvider.overrideWithValue(false),
          canViewInventoryReportsProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('am')],
          home: const ReportsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports Restricted'), findsOneWidget);
  });
}
