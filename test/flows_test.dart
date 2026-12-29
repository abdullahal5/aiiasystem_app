import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/app.dart';
import 'package:peptide/models/compound.dart';
import 'package:peptide/models/dose_plan.dart';
import 'package:peptide/models/dose_schedule.dart';
import 'package:peptide/models/protocol.dart';
import 'package:peptide/models/reminder_settings.dart';
import 'package:peptide/models/user_profile.dart';
import 'package:peptide/screens/home/home_nav_bar.dart';
import 'package:peptide/services/auth_service.dart';
import 'package:peptide/state/app_scope.dart';
import 'package:peptide/widgets/app_button.dart';

// Wednesday, 5 PM
final _now = DateTime(2025, 4, 16, 17);

ProtocolDraft _draft({DateTime? start}) => ProtocolDraft(
  compound: Compound.catalog.first,
  form: SupplyForm.powder,
  plan: const DosePlan(steps: [DoseStep(amount: 5)]),
  schedule: DoseSchedule(
    frequency: Frequency.weekly,
    start: start ?? DateTime(2025, 4, 17),
  ),
  reminders: const ReminderSettings(times: [ClockTime(9, 0)]),
  vial: VialInput(
    drugMg: 25,
    volumeMl: 2,
    reconstitutedOn: DateTime(2025, 4, 16),
  ),
);

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  late AppServices services;
  setUp(() => services = AppServices(now: () => _now, tourMode: false));

  Future<void> open(
    WidgetTester tester,
    String route, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PeptideApp(initialRoute: route, services: services),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // Long lists only build what is near the screen.
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tap(tester, find.text(text).last);
  }

  /// Finds a number field by its accessibility label.
  Future<void> enter(WidgetTester tester, String label, String value) async {
    final field = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      ),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, label))
          .onPressed !=
      null;

  /// Fills the steps shared by every form, up to the reminders.
  Future<void> fillProtocol(WidgetTester tester, String form) async {
    await tapText(tester, 'Tap to choose');
    await tapText(tester, 'Tirzepatide');
    await tapText(tester, form);
    await tapText(tester, 'Continue');
    await enter(tester, 'Current dose', '5');
    await tapText(tester, 'Continue');
    expect(enabled(tester, 'Continue'), isFalse);
    await tapText(tester, 'Weekly');
    await tapText(tester, 'Select a date');
    await tapText(tester, '17');
    await tapText(tester, 'OK');
    expect(find.text('Thursday'), findsOneWidget);
    await tapText(tester, 'Continue');
    await tapText(tester, '9:00 AM');
  }

  testWidgets('sign up verifies the email, then starts onboarding', (
    tester,
  ) async {
    await open(tester, AppRoutes.signUp);
    expect(enabled(tester, 'Create secure account'), isFalse);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sarah Miller');
    await tester.enterText(fields.at(1), 'sarah@example.com');
    await tester.enterText(fields.at(2), 'weakpass');
    await tester.pump();
    expect(enabled(tester, 'Create secure account'), isFalse);
    await tester.enterText(fields.at(2), 'Strong123');
    await tester.pump();
    await tapText(tester, 'Create secure account');

    await tester.enterText(find.byType(TextField), '9999');
    await tester.pump();
    await tapText(tester, 'Continue');
    expect(find.textContaining('not correct'), findsOneWidget);
    await tester.enterText(find.byType(TextField), DemoAuthService.code);
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Congratulations!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Confirm you are 18 or older.'), findsOneWidget);
    expect(services.session.profile!.shortName, 'Sarah M.');
  });

  testWidgets('password reset asks for email, code and new password', (
    tester,
  ) async {
    await services.auth.signUp(
      name: 'Sarah Miller',
      email: 'sarah@example.com',
      password: 'Strong123',
    );
    await open(tester, AppRoutes.login);
    await tapText(tester, 'Forgot password?');
    await tester.enterText(find.byType(TextFormField), 'sarah@example.com');
    await tapText(tester, 'Send code');
    // Resending becomes possible once the countdown ends.
    expect(find.text('Resend code'), findsNothing);
    for (var i = 0; i < 45; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Resend code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), DemoAuthService.code);
    await tester.pump();
    await tapText(tester, 'Continue');

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'Newpass123');
    await tester.enterText(fields.last, 'Different1');
    await tapText(tester, 'Save password');
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.enterText(fields.last, 'Newpass123');
    await tester.tap(find.text('Save password'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Password updated'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);

    final login = find.byType(TextFormField);
    await tester.enterText(login.first, 'sarah@example.com');
    await tester.enterText(login.last, 'Strong123');
    await tapText(tester, 'Sign In');
    expect(find.textContaining('not correct'), findsOneWidget);
    await tester.enterText(login.last, 'Newpass123');
    await tapText(tester, 'Sign In');
    expect(find.text('Welcome back, Sarah M.'), findsOneWidget);
  });

  testWidgets('creates a powder vial protocol and shows it on Home', (
    tester,
  ) async {
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Create your first protocol');
    await fillProtocol(tester, 'Powder vial');
    await tapText(tester, 'Continue');
    expect(find.text('5 of 5'), findsOneWidget);
    await enter(tester, 'Vial powder amount', '25');
    await enter(tester, 'Bacteriostatic water added', '3');
    expect(find.text('60 units'), findsOneWidget);

    // The calculator starts from these values and returns the confirmed ones.
    await tapText(tester, 'Open calculator');
    expect(find.text('From: Tirzepatide protocol'), findsOneWidget);
    await enter(tester, 'Bacteriostatic water added', '2');
    expect(enabled(tester, 'Use this calculation'), isFalse);
    await tapText(tester, 'I have double-checked these values.');
    await tapText(tester, 'Use this calculation');
    expect(find.text('40 units'), findsOneWidget);

    await tapText(tester, 'When was it mixed?');
    await tapText(tester, 'OK');
    await tapText(tester, 'Review protocol');
    expect(find.text('Weekly · Thursday'), findsOneWidget);
    expect(find.text('25 mg + 2 mL · 40 units'), findsOneWidget);
    expect(enabled(tester, 'Save & activate protocol'), isFalse);
    await tester.tap(find.textContaining('I have confirmed'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save & activate protocol');
    expect(find.text('Tirzepatide is ready'), findsOneWidget);
    expect(find.text('Tomorrow · 9:00 AM'), findsOneWidget);

    await tapText(tester, 'Go to Home');
    expect(find.text('16'), findsOneWidget);
    expect(find.text('Nothing scheduled today'), findsOneWidget);
  });

  testWidgets('a pen protocol has four steps and no vial', (tester) async {
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Create your first protocol');
    await fillProtocol(tester, 'Pen');
    expect(find.text('4 of 4'), findsOneWidget);
    await tapText(tester, 'Review protocol');
    expect(find.text('Vial & draw'), findsNothing);
  });

  testWidgets('leaving a started protocol asks first', (tester) async {
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Create your first protocol');
    await tapText(tester, 'Tap to choose');
    await tester.enterText(find.byType(TextField), 'My compound');
    await tester.pumpAndSettle();
    await tapText(tester, 'Add “My compound”');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this protocol?'), findsOneWidget);
    await tapText(tester, 'Keep editing');
    expect(find.text('My compound'), findsOneWidget);
  });

  testWidgets('logging early asks first and can be undone', (tester) async {
    services.protocols.add(_draft());
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Log dose now');
    expect(find.text('Log this dose early?'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(services.protocols.nextDose()!.time.day, 17);
    await tapText(tester, 'Log dose now');
    await tapText(tester, 'I took it');
    expect(services.protocols.nextDose()!.time.day, 24);
    await tapText(tester, 'Undo');
    expect(services.protocols.nextDose()!.time.day, 17);
  });

  testWidgets('a dose due today can be taken or skipped', (tester) async {
    services.protocols.add(_draft(start: DateTime(2025, 4, 16)));
    await open(tester, AppRoutes.home);
    expect(find.text('NOW'), findsOneWidget);
    await tapText(tester, 'Skip');
    expect(find.text('Skipped'), findsOneWidget);
    await tapText(tester, 'Undo');
    await tapText(tester, 'Take');
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('80% left'), findsOneWidget);
    expect(find.text('1-week streak'), findsOneWidget);
  });

  testWidgets('daily check-in counts what is done', (tester) async {
    services.protocols.add(_draft());
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Add weight');
    await tester.enterText(find.byType(TextFormField), '168.4');
    await tapText(tester, 'Save');
    expect(find.text('168.4 lb'), findsOneWidget);
    await tapText(tester, 'Tap to add a glass');
    expect(find.text('1 / 8 glasses'), findsOneWidget);
    await tapText(tester, 'How do you feel?');
    await tapText(tester, 'Feeling great');
    expect(find.text('2 of 3 complete'), findsOneWidget);
  });

  testWidgets('the calculator blocks draws that do not fit', (tester) async {
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Try the calculator');
    expect(find.text('Enter all values to calculate'), findsOneWidget);
    await enter(tester, 'Vial powder amount', '25');
    await enter(tester, 'Bacteriostatic water added', '2');
    await enter(tester, 'Desired dose', '5');
    expect(find.text('40 unit mark'), findsOneWidget);
    await tapText(tester, 'I have double-checked these values.');
    expect(enabled(tester, 'Use in a new protocol'), isTrue);

    // Changing anything needs a new confirmation.
    await tapText(tester, '0.3 mL · 30 U');
    expect(find.textContaining('Choose a larger size'), findsOneWidget);
    expect(enabled(tester, 'Use in a new protocol'), isFalse);
    await tapText(tester, '1 mL · 100 U');
    expect(enabled(tester, 'Use in a new protocol'), isFalse);
    await tapText(tester, 'I have double-checked these values.');
    await tapText(tester, 'Use in a new protocol');
    expect(find.text('Compound & form'), findsOneWidget);
  });

  testWidgets('the reconstitution helper starts the next vial', (tester) async {
    services.protocols.add(_draft());
    await open(tester, AppRoutes.home);
    await tapText(tester, 'Reconstitution helper →');
    await tapText(tester, 'I have double-checked these values.');
    await tapText(tester, 'Start vial 2 with these values');
    expect(services.protocols.protocols.single.vial!.number, 2);
  });

  testWidgets('new screens fit a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    services.session.signIn(
      const UserProfile(name: 'Sarah Miller', email: 'a@b.co'),
    );
    services.protocols.add(_draft(start: DateTime(2025, 4, 16)));
    await open(tester, AppRoutes.home, size: const Size(320, 568));
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tapText(tester, 'Reconstitution helper →');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.descendant(
        of: find.byType(HomeNavBar),
        matching: find.text('Protocols'),
      ),
    );
    await tapText(tester, 'New protocol');
    await tapText(tester, 'Tap to choose');
    await tapText(tester, 'Tirzepatide');
    await tapText(tester, 'Powder vial');
    await tapText(tester, 'Continue');
    await enter(tester, 'Current dose', '2.5');
    await tapText(tester, 'Add dose step');
    await enter(tester, 'Step 2 dose', '5');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Custom');
    await tapText(tester, 'Mon');
    await tapText(tester, 'Select a date');
    await tapText(tester, 'OK');
    await tapText(tester, 'Continue');
    await tapText(tester, '9:00 AM');
    await tapText(tester, 'Continue');
    expect(tester.takeException(), isNull);
  });
}
