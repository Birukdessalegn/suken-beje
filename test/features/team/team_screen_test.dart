import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/theme/app_theme.dart';
import 'package:suken_beje/features/team/domain/entities/team_member.dart';
import 'package:suken_beje/features/team/presentation/providers/team_providers.dart';
import 'package:suken_beje/features/team/presentation/screens/team_screen.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  testWidgets('TeamScreen renders members and invite FAB for owner',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          canManageTeamProvider.overrideWithValue(true),
          shopMembersProvider.overrideWith(
            (_) => Stream.value([
              TeamMember(
                uid: 'u1',
                shopId: 's1',
                role: ShopRole.owner,
                isActive: true,
                displayName: 'Biruk',
                joinedAt: now,
              ),
            ]),
          ),
          shopInvitationsProvider.overrideWith((_) => Stream.value(const [])),
          shopAuditLogsProvider.overrideWith((_) => Stream.value(const [])),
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
          home: const TeamScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Members'), findsOneWidget);
    expect(find.text('Invitations'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Biruk'), findsOneWidget);
    expect(find.text('Invite'), findsOneWidget);
  });
}
