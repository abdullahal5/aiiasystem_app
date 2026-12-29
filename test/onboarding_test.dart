import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/app.dart';
import 'package:peptide/screens/onboarding/onboarding_flow.dart';
import 'package:peptide/services/photo_picker.dart';
import 'package:peptide/state/app_scope.dart';
import 'package:peptide/theme/app_theme.dart';
import 'package:peptide/widgets/app_button.dart';
import 'package:peptide/widgets/stepper_field.dart';

class _FakePicker implements PhotoPicker {
  final sources = <PhotoSource>[];

  @override
  Future<String?> pick(PhotoSource source) async {
    sources.add(source);
    return '/missing/photo.jpg';
  }
}

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await inter.load();
  });

  Future<void> start(
    WidgetTester tester, {
    PhotoPicker? picker,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppScope(
        services: AppServices(
          now: () => DateTime(2026, 6, 15),
          tourMode: false,
        ),
        child: MaterialApp(
          theme: AppTheme.light,
          routes: {AppRoutes.home: (_) => const Scaffold(body: Text('HOME'))},
          home: OnboardingFlow(
            photoPicker: picker ?? _FakePicker(),
            now: () => DateTime(2026, 6, 15),
          ),
        ),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await tap(tester, find.text(field));
    await tester.scrollUntilVisible(
      find.text(option),
      option.compareTo('1991') > 0 ? -100 : 100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text(option).last);
  }

  bool canContinue(WidgetTester tester) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Continue'))
          .onPressed !=
      null;

  Future<void> next(WidgetTester tester) async {
    expect(canContinue(tester), isTrue);
    await tap(tester, find.text('Continue'));
  }

  Future<void> passAge(WidgetTester tester) async {
    await tap(tester, find.text('MONTH'));
    await tap(tester, find.text('January'));
    await tap(tester, find.text('DAY'));
    await tap(tester, find.text('2'));
    await choose(tester, 'YEAR', '1991');
    await tap(tester, find.textContaining('I understand'));
    await next(tester);
  }

  testWidgets('blocks minors even when they accept', (tester) async {
    await start(tester);
    await tap(tester, find.textContaining('I understand'));
    await tap(tester, find.text('MONTH'));
    await tap(tester, find.text('January'));
    await tap(tester, find.text('DAY'));
    await tap(tester, find.text('2'));
    await choose(tester, 'YEAR', '2015');
    expect(find.textContaining('You must be 18'), findsOneWidget);
    expect(canContinue(tester), isFalse);
  });

  testWidgets('completes the whole flow', (tester) async {
    final picker = _FakePicker();
    await start(tester, picker: picker);
    expect(canContinue(tester), isFalse);
    // Pages start at the top, just below the progress bar.
    expect(tester.getTopLeft(find.text('BEFORE WE BEGIN')).dy, lessThan(120));
    await passAge(tester);

    expect(canContinue(tester), isFalse);
    await tap(tester, find.text('Both'));
    await next(tester);

    await tap(tester, find.byIcon(Icons.add_rounded).first);
    expect(find.textContaining('5′ 8″'), findsOneWidget);
    await tap(tester, find.text('kg / cm'));
    expect(find.textContaining('76.4'), findsOneWidget);
    await tap(tester, find.text('CURRENT WEIGHT'));
    await tester.enterText(find.byType(TextFormField), '80,5');
    await tap(tester, find.text('Save'));
    expect(find.textContaining('80.5'), findsOneWidget);
    await next(tester);

    await tap(tester, find.text('Front side'));
    await tap(tester, find.text('Choose from library'));
    expect(picker.sources, [PhotoSource.gallery]);
    await tap(tester, find.text('Front side'));
    expect(find.text('Remove photo'), findsOneWidget);
    await tap(tester, find.text('Remove photo'));
    await next(tester);

    expect(canContinue(tester), isFalse);
    await tester.enterText(find.byType(TextField), 'peni');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Penicillin'));
    expect(find.byType(InputChip), findsOneWidget);
    await tap(tester, find.text('Add Medication or Supplement'));
    await tester.enterText(find.byType(TextFormField).first, 'Metformin');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(find.text('Metformin'), findsOneWidget);
    await tap(tester, find.textContaining('None of the above'));
    await next(tester);

    await tester.enterText(find.byType(TextFormField).first, 'Elena Rivera');
    await tap(tester, find.text('RELATIONSHIP'));
    await tap(tester, find.text('Spouse'));
    await tester.enterText(find.byType(TextFormField).last, '+15552348901');
    await tester.pumpAndSettle();
    await next(tester);

    expect(find.text('Set up your first protocol.'), findsOneWidget);
    await tap(tester, find.text('Skip for now'));
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('going back keeps answers', (tester) async {
    await start(tester);
    await passAge(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('January'), findsOneWidget);
    expect(canContinue(tester), isTrue);
  });

  testWidgets('holding a stepper repeats, then stops', (tester) async {
    var steps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StepperField(
            label: 'Weight',
            value: '1',
            onStep: (step) => steps += step,
            onEdit: () {},
          ),
        ),
      ),
    );
    final hold = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.add_rounded)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    await hold.up();
    await tester.pump();
    final atRelease = steps;
    expect(atRelease, greaterThan(2));
    await tester.pump(const Duration(seconds: 1));
    expect(steps, atRelease);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester, size: const Size(320, 568));
    await passAge(tester);
    await tap(tester, find.text('Both'));
    await next(tester);
    await next(tester);
    await next(tester);
    await tap(tester, find.textContaining('No Known Allergies'));
    await tap(tester, find.textContaining('None of the above'));
    await next(tester);
    expect(tester.takeException(), isNull);
  });
}
