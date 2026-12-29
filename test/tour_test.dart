import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/app.dart';
import 'package:peptide/models/dose.dart';
import 'package:peptide/models/dose_plan.dart';
import 'package:peptide/models/protocol.dart';
import 'package:peptide/state/app_scope.dart';
import 'package:peptide/tour/tour_samples.dart';
import 'package:peptide/widgets/app_button.dart';

final _now = DateTime(2025, 4, 16, 17);

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  late AppServices services;
  setUp(() => services = AppServices(now: () => _now, tourMode: true));

  Future<void> open(WidgetTester tester, String route) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PeptideApp(initialRoute: route, services: services),
    );
    await tester.pumpAndSettle();
  }

  /// Taps a main button, which must be enabled.
  Future<void> press(WidgetTester tester, String label) async {
    final button = find.widgetWithText(AppButton, label);
    expect(tester.widget<AppButton>(button).onPressed, isNotNull);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('sign up to active protocol without typing anything', (
    tester,
  ) async {
    await open(tester, AppRoutes.signUp);
    await press(tester, 'Create secure account');
    await press(tester, 'Continue');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    for (var page = 0; page < 6; page++) {
      await press(tester, 'Continue');
      await tester.pumpAndSettle();
    }
    expect(services.session.intake, isNull);
    await press(tester, 'Set up first protocol');
    await tester.pumpAndSettle();
    expect(services.session.intake!.contact.issue, isNull);
    for (var page = 0; page < 4; page++) {
      await press(tester, 'Continue');
      await tester.pumpAndSettle();
    }
    await press(tester, 'Review protocol');
    await tester.pumpAndSettle();
    await press(tester, 'Save & activate protocol');
    await tester.pumpAndSettle();
    expect(find.text('Tirzepatide is ready'), findsOneWidget);
  });

  testWidgets('login and password reset work without typing', (tester) async {
    await open(tester, AppRoutes.login);
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await press(tester, 'Send code');
    await tester.pumpAndSettle();
    await press(tester, 'Continue');
    await tester.pumpAndSettle();
    await press(tester, 'Save password');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await press(tester, 'Sign In');
    await tester.pumpAndSettle();
    expect(find.text('Create your first protocol'), findsWidgets);
  });

  testWidgets('the quick tour opens a filled Home', (tester) async {
    await open(tester, AppRoutes.welcome);
    await tester.tap(find.text('Patient app'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, Sarah M.'), findsOneWidget);
    expect(find.text('BPC-157'), findsOneWidget);
    expect(services.protocols.protocols, hasLength(2));
    final weekly = services.protocols.protocols.first;
    expect(services.protocols.vialStatus(weekly)!.dosesLeft, 3);
  });

  testWidgets('the calculator shows a sample result, then uses it', (
    tester,
  ) async {
    await open(tester, AppRoutes.home);
    await tester.tap(find.text('Try the calculator'));
    await tester.pumpAndSettle();
    await press(tester, 'Use in a new protocol');
    await tester.pumpAndSettle();
    expect(find.text('40 unit mark'), findsOneWidget);
    await press(tester, 'Use in a new protocol');
    await tester.pumpAndSettle();
    expect(find.text('Compound & form'), findsOneWidget);
  });

  testWidgets('tour shortcuts are absent when tour mode is off', (
    tester,
  ) async {
    services = AppServices(now: () => _now, tourMode: false);
    await open(tester, AppRoutes.welcome);
    expect(find.textContaining('Quick tour'), findsNothing);
  });

  test('samples are valid for every dose unit and keep real answers', () {
    for (final unit in DoseUnit.values) {
      for (final amount in [null, 60.0]) {
        var draft = ProtocolDraft(
          plan: DosePlan(
            unit: unit,
            steps: [DoseStep(amount: amount)],
          ),
        );
        for (var step = 0; step < 5; step++) {
          draft = TourSamples.protocolStep(draft, step, _now);
        }
        expect(draft.compoundIssue, isNull);
        expect(draft.plan.issue, isNull);
        expect(draft.schedule.issue, isNull);
        expect(draft.reminders.issue, isNull);
        expect(draft.vialIssue, isNull, reason: '$unit $amount');
        if (amount != null) expect(draft.plan.currentAmount, amount);
      }
    }
  });
}
