import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/app.dart';
import 'package:peptide/screens/home/home_nav_bar.dart';
import 'package:peptide/screens/splash_screen.dart';
import 'package:peptide/state/app_scope.dart';

void main() {
  // The default test font is far wider than Inter and distorts the layout.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('splash leads through welcome and role to sign up', (
    tester,
  ) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const PeptideApp());
    expect(find.text('Titra'), findsOneWidget);

    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Role'), findsOneWidget);

    await tester.tap(find.text('Continue as Patient'));
    await tester.pumpAndSettle();
    expect(find.text('Create account.'), findsOneWidget);
  });

  testWidgets('login validates its fields', (tester) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      PeptideApp(
        initialRoute: AppRoutes.login,
        services: AppServices(tourMode: false),
      ),
    );
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
    await tester.enterText(find.byType(TextFormField).last, 'secret');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsNothing);
    expect(find.text('Create your first protocol'), findsWidgets);
  });

  for (final route in [
    AppRoutes.welcome,
    AppRoutes.role,
    AppRoutes.signUp,
    AppRoutes.login,
    AppRoutes.home,
  ]) {
    testWidgets('$route fits a small phone with large text', (tester) async {
      setSize(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(PeptideApp(initialRoute: route));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home shows its card above a compact tab bar', (tester) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const PeptideApp(initialRoute: AppRoutes.home));
    expect(tester.getSize(find.byType(HomeNavBar)).height, lessThan(120));
    await tester.tap(find.text('Library'));
    await tester.pump();
    expect(find.text('Coming soon'), findsOneWidget);
  });
}
