import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:suken_beje/core/routing/app_back_button_listener.dart';
import 'package:suken_beje/generated/app_localizations.dart';

void main() {
  late GoRouter router;

  Future<void> pumpApp(
    WidgetTester tester,
    String initialLocation, {
    Future<bool> Function()? lockApp,
  }) async {
    router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => AppBackButtonListener(
            router: GoRouter.of(context),
            lockApp: lockApp ?? () async => true,
            child: const Scaffold(body: Text('Home screen')),
          ),
        ),
        GoRoute(
          path: '/inventory',
          builder: (context, state) => AppBackButtonListener(
            router: GoRouter.of(context),
            lockApp: lockApp ?? () async => true,
            child: const Scaffold(body: Text('Inventory screen')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('system back from another screen returns to home',
      (tester) async {
    await pumpApp(tester, '/inventory');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Home screen'), findsOneWidget);
    expect(find.text('Inventory screen'), findsNothing);
  });

  testWidgets('system back from home asks before locking and exiting',
      (tester) async {
    await pumpApp(tester, '/dashboard');

    final backButtonPress = tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Lock Suken Beje?'), findsOneWidget);
    expect(
      find.text(
        'Your shop session stays signed in. When you return, unlock with biometrics or choose email sign-in.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Lock & Exit'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await backButtonPress;

    expect(find.text('Home screen'), findsOneWidget);
    expect(find.text('Lock Suken Beje?'), findsNothing);
  });

  testWidgets('confirming lock persists biometric lock before exiting',
      (tester) async {
    var lockRequested = false;
    await pumpApp(
      tester,
      '/dashboard',
      lockApp: () async {
        lockRequested = true;
        return true;
      },
    );

    final backButtonPress = tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lock & Exit'));
    await tester.pumpAndSettle();
    await backButtonPress;

    expect(lockRequested, isTrue);
  });
}
