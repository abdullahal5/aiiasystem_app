import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/app.dart';
import 'package:peptide/models/doctor/appointment.dart';
import 'package:peptide/models/doctor/doctor_application.dart';
import 'package:peptide/screens/doctor/patient/patient_tab.dart';
import 'package:peptide/state/app_scope.dart';
import 'package:peptide/tour/doctor_samples.dart';
import 'package:peptide/widgets/app_button.dart';
import 'package:peptide/widgets/number_field.dart';
import 'package:peptide/widgets/step_flow.dart';

final _now = DateTime(2025, 4, 16, 9, 2);

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  late AppServices services;
  setUp(() => services = AppServices(now: () => _now, tourMode: true));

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
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('a doctor signs up, is verified in the tour and gets Home', (
    tester,
  ) async {
    await open(tester, AppRoutes.role);
    await tap(tester, find.text('Continue as Doctor'));
    await tester.ensureVisible(find.text('Create secure account'));
    await tester.tap(find.text('Create secure account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Continue'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Join as a Doctor'), findsOneWidget);
    expect(find.textContaining('of 5'), findsNothing);
    for (var page = 1; page <= 5; page++) {
      await tap(tester, find.widgetWithText(AppButton, 'Continue'));
      expect(find.text('$page of 5'), findsOneWidget);
    }
    await tap(tester, find.text('Submit for Verification'));
    expect(find.text('Thank You'), findsOneWidget);
    final account = services.doctor.account;
    expect(account.status, VerificationStatus.inReview);
    expect(account.application!.professional.issue(_now), isNull);
    expect(account.application!.license.issue(_now), isNull);
    await tap(tester, find.text('Go to Dashboard'));
    expect(find.text('Dr. Sarah Chen'), findsOneWidget);
    expect(find.text('3 visits today'), findsOneWidget);
  });

  testWidgets('without tour mode steps need answers and Home stays pending', (
    tester,
  ) async {
    services = AppServices(now: () => _now, tourMode: false);
    services.session.signIn(DoctorSamples.profile);
    await open(tester, AppRoutes.doctorOnboarding);
    await tap(tester, find.text('Continue'));
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Continue'))
          .onPressed,
      isNull,
    );
    services.doctor.account.submit(DoctorSamples.application(_now));
    await open(tester, AppRoutes.doctorSubmitted);
    await tester.pumpWidget(const SizedBox());
    await open(tester, AppRoutes.doctorSubmitted);
    await tap(tester, find.text('Go to Dashboard'));
    expect(find.text('Verification in progress'), findsOneWidget);
    expect(find.text('Nothing scheduled'), findsOneWidget);
    await tap(tester, find.text('Book'));
    expect(find.textContaining('once you have a patient'), findsOneWidget);
  });

  testWidgets('join, complete and undo a visit', (tester) async {
    DoctorSamples.seed(services);
    await open(tester, AppRoutes.doctorHome);
    await tap(tester, find.text('Details ›'));
    expect(find.text('Appointment starts in 28 minutes'), findsOneWidget);
    expect(find.text('Mark as Complete'), findsNothing);
    await tap(tester, find.text('Join video visit'));
    expect(find.textContaining('No sound or video is sent'), findsOneWidget);
    await tap(tester, find.byIcon(Icons.call_end_rounded));
    await tap(tester, find.text('Mark as Complete'));
    expect(find.text('This visit is complete'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('Visit in progress'), findsOneWidget);
  });

  testWidgets('reschedule and cancel a visit', (tester) async {
    DoctorSamples.seed(services);
    final visit = services.doctor.appointments.next!;
    await open(tester, AppRoutes.doctorHome);
    await tap(tester, find.text('Reschedule'));
    await tap(tester, find.text('Move visit'));
    expect(find.text('Choose a new time'), findsOneWidget);
    await tap(tester, find.text('4:00 PM'));
    await tap(tester, find.text('Move visit'));
    expect(
      services.doctor.appointments.byId(visit.id)!.start,
      DateTime(2025, 4, 16, 16),
    );
    services.doctor.appointments.replace(visit);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Details ›'));
    await scrollTo(tester, find.text('Cancel Visit'));
    await tap(tester, find.text('Cancel Visit'));
    await tap(tester, find.text('Cancel visit'));
    expect(
      services.doctor.appointments.byId(visit.id)!.status,
      VisitStatus.cancelled,
    );
  });

  testWidgets('book a visit from Home', (tester) async {
    DoctorSamples.seed(services);
    await open(tester, AppRoutes.doctorHome);
    await tap(tester, find.text('Book'));
    await tap(tester, find.text('Select'));
    await tap(tester, find.text('Elena Petrova'));
    await tap(tester, find.text('5:00 PM'));
    await tap(tester, find.text('Book visit'));
    expect(services.doctor.appointments.forPatient(5), hasLength(1));
  });

  testWidgets('prescribe, change and discontinue a medicine', (tester) async {
    DoctorSamples.seed(services);
    await open(tester, AppRoutes.doctorHome);
    await tap(tester, find.text('Patients'));
    await tap(tester, find.text('Marcus Lee'));
    await tap(tester, find.text('Plan'));
    await tap(tester, find.text('Add medication'));
    await tap(tester, find.text('Prescribe'));
    expect(find.text('Choose a medication'), findsOneWidget);
    await tap(tester, find.text('Select'));
    await tap(tester, find.text('Tirzepatide'));
    await tester.enterText(
      find.descendant(
        of: find.byType(NumberField),
        matching: find.byType(TextField),
      ),
      '2.5',
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Prescribe'));
    final marcus = services.doctor.patients.byId(4)!;
    expect(
      marcus.active.last.instructions,
      'Inject 2.5 mg under the skin once weekly.',
    );
    await tap(tester, find.text('Discontinue').last);
    await tap(tester, find.text('Discontinue').last);
    expect(services.doctor.patients.byId(4)!.active, hasLength(1));
  });

  testWidgets('chat, review and log out', (tester) async {
    DoctorSamples.seed(services);
    await open(tester, AppRoutes.doctorHome);
    await tap(tester, find.text('Labs to review'));
    await tap(tester, find.text('Monami Moon'));
    await tap(tester, find.text('Mark as reviewed'));
    expect(find.text('Labs (3)'), findsOneWidget);
    await tap(tester, find.text('Refills (3)'));
    await tap(tester, find.text('Approve'));
    expect(find.text('Refills (2)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Back'));

    await tap(tester, find.text('Chat'));
    await tap(tester, find.text('Daniel Brooks'));
    expect(services.doctor.chats.isUnread(2), isFalse);
    await tester.enterText(find.byType(TextField), 'That can happen.');
    await tap(tester, find.byTooltip('Send'));
    expect(find.text('That can happen.'), findsOneWidget);
    await tap(tester, find.byTooltip('Back'));

    await tap(tester, find.text('More'));
    await scrollTo(tester, find.text('Log out'));
    await tap(tester, find.text('Log out'));
    await tap(tester, find.widgetWithText(AppButton, 'Log out'));
    expect(find.text('Get started'), findsOneWidget);
    expect(services.session.profile, isNull);
  });

  testWidgets('the sample doctor can sign in from Login', (tester) async {
    await open(tester, AppRoutes.login);
    await tap(tester, find.text('Sign in as the sample doctor'));
    expect(find.text('Dr. Sarah Chen'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(390, 844), 1.5),
  ]) {
    testWidgets('no overflow at $size with text x$scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      DoctorSamples.seed(services);
      Future<void> scrollAll() async {
        final list = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        );
        for (var i = 0; i < 12; i++) {
          await tester.drag(list.first, const Offset(0, -350));
          await tester.pump();
        }
        await tester.pumpAndSettle();
      }

      await open(tester, AppRoutes.doctorHome, size: size);
      await scrollAll();
      for (final tab in ['Patients', 'Appointments', 'Chat', 'More']) {
        await tap(tester, find.text(tab).last);
        await scrollAll();
      }
      await tap(tester, find.text('Home'));
      await tap(tester, find.text('Details ›'));
      await scrollAll();
      await tap(tester, find.byTooltip('Back'));
      await tap(tester, find.text('Patients'));
      await tap(tester, find.text('Monami Moon'));
      for (final tab in PatientTab.values) {
        await tap(tester, find.text(tab.label));
        await scrollAll();
      }
      await tap(tester, find.text('Plan'));
      await tap(tester, find.text('Add medication'));
      for (var i = 0; i < 6; i++) {
        await tester.drag(
          find
              .descendant(
                of: find.byType(FormSheet),
                matching: find.byType(SingleChildScrollView),
              )
              .first,
          const Offset(0, -250),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
      }
    });
  }
}
