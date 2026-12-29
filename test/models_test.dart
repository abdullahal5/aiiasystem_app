import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/models/birth_date.dart';
import 'package:peptide/models/body_metrics.dart';
import 'package:peptide/models/emergency_contact.dart';
import 'package:peptide/models/medical_history.dart';

void main() {
  group('BirthDate', () {
    const birthday = BirthDate(year: 2008, month: 6, day: 15);

    test('becomes adult exactly on the 18th birthday', () {
      expect(birthday.isAdult(DateTime(2026, 6, 14, 23, 59)), isFalse);
      expect(birthday.isAdult(DateTime(2026, 6, 15)), isTrue);
    });

    test('is neither adult nor underage while incomplete', () {
      const partial = BirthDate(year: 2020);
      expect(partial.isAdult(DateTime(2026)), isFalse);
      expect(partial.isUnderage(DateTime(2026)), isFalse);
    });

    test('clears a day that the new month does not have', () {
      const date = BirthDate(year: 2001, month: 1, day: 31);
      expect(date.copyWith(month: 2).day, isNull);
      expect(date.copyWith(month: 3).day, 31);
      const leap = BirthDate(year: 2000, month: 2, day: 29);
      expect(leap.copyWith(year: 2001).day, isNull);
    });
  });

  group('BodyMetrics', () {
    const metrics = BodyMetrics();

    test('shows the same body in both unit systems', () {
      final metric = metrics.copyWith(units: UnitSystem.metric);
      expect(metrics.formatWeight(metrics.currentKg), '168.4');
      expect(metric.formatWeight(metric.currentKg), '76.4');
      expect(metric.formatWeight(metric.targetKg), '70.3');
      expect(UnitSystem.imperial.formatHeight(67), '5′ 7″');
      expect(UnitSystem.metric.heightFromCm(metric.heightCm), 170);
    });

    test('steps by whole inches and half pounds', () {
      final taller = metrics.copyWith(heightCm: metrics.stepHeight(1));
      expect(UnitSystem.imperial.heightFromCm(taller.heightCm), 68);
      final heavier = metrics.stepWeight(metrics.currentKg, 1);
      expect(metrics.formatWeight(heavier), '168.9');
    });

    test('stays within limits', () {
      expect(metrics.copyWith(currentKg: 5).currentKg, BodyMetrics.minKg);
      expect(metrics.copyWith(heightCm: 999).heightCm, BodyMetrics.maxHeightCm);
    });
  });

  group('MedicalHistory', () {
    test('"none" and specific answers exclude each other', () {
      var history = const MedicalHistory().addAllergy('Latex');
      history = history.withNoAllergies(true);
      expect(history.allergies, isEmpty);
      history = history.addAllergy(' Soy ');
      expect(history.noAllergies, isFalse);
      expect(history.allergies, ['Soy']);

      history = history.withNoConditions(true);
      history = history.toggleCondition(HealthCondition.thyroid);
      expect(history.noConditions, isFalse);
    });

    test('ignores duplicate allergies', () {
      final history = const MedicalHistory()
          .addAllergy('Latex')
          .addAllergy('latex');
      expect(history.allergies, ['Latex']);
    });

    test('needs both questions answered', () {
      var history = const MedicalHistory();
      expect(history.issue, contains('allergies'));
      history = history.withNoAllergies(true);
      expect(history.issue, contains('conditions'));
      expect(history.withNoConditions(true).issue, isNull);
    });
  });

  test('EmergencyContact needs a name, relationship and real phone', () {
    const contact = EmergencyContact(name: 'Elena', relationship: 'Spouse');
    expect(contact.issue, isNotNull);
    expect(contact.copyWith(phone: '123').issue, isNotNull);
    expect(contact.copyWith(phone: '+1 (555) 234-8901').issue, isNull);
  });
}
