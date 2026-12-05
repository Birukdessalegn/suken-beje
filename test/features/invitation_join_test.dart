import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suken_beje/features/authentication/presentation/screens/invitation_join_screen.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  testWidgets('invitation form requires a valid contact and six-digit code',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: InvitationJoinScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Verify code and join shop'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter the 6-digit invitation code.'), findsOneWidget);
  });
}
