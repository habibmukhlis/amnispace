import 'package:amnispace/domain/plan.dart';
import 'package:amnispace/domain/quests.dart';
import 'package:amnispace/domain/words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('addDays', () {
    test('handles month, year, and DST boundary transitions cleanly', () {
      expect(addDays('2026-12-30', 3), '2027-01-02');
      expect(addDays('2026-10-31', 1), '2026-11-01');
      expect(addDays('2026-11-01', 1), '2026-11-02');
      expect(addDays('2026-03-07', 1), '2026-03-08');
      expect(addDays('2026-03-08', 1), '2026-03-09');
    });
  });

  group('plan scheduling', () {
    test('shifts subsequent days when earlier days are marked missed', () {
      expect(effectiveDate(1, []), planStart);
      expect(effectiveDate(2, [1]), '2026-12-11');
      expect(effectiveDate(4, [1, 3]), '2026-12-14');
    });

    test('resolves phases and cycles manzil 1-30', () {
      expect(planDayFor('2026-12-08', []).phase, PlanPhase.before);
      expect(planDayFor('2026-12-09', []).day, 1);
      expect(planDayFor('2026-12-18', []).day, 10);
      expect(planDayFor('2026-12-19', []).phase, PlanPhase.manzil);
      expect(manzilJuzFor('2026-12-19', []), 1);
      expect(manzilJuzFor('2027-01-18', []), 1);
      expect(manzilJuzFor('2026-12-19', [2]), isNull);
      expect(manzilJuzFor('2026-12-20', [2]), 1);
    });

    test('detects Fridays and weekday morning windows', () {
      expect(isFriday('2026-12-11'), isTrue);
      expect(isFriday('2026-12-10'), isFalse);
      expect(morningWindow('2026-12-10'), contains('09:00 lesson'));
      expect(morningWindow('2026-12-11'), contains('7:30am'));
      expect(morningWindow('2026-12-12'), contains('10:00am'));
    });
  });

  group('words & quests', () {
    test('counts English and Arabic tokens with letters or digits', () {
      expect(countWords(''), 0);
      expect(countWords('  — ... '), 0);
      expect(countWords('ق والقرآن المجيد'), 3);
      expect(countWords('Surah Qaf 50:16 — pause'), 4);
    });

    test('enforces all questions answered and minimum word count', () {
      final journal = questsList.firstWhere((q) => q.id == 'journal');
      expect(questComplete(journal, ['one', '', 'three']), isFalse);
      expect(questComplete(journal, ['short', 'answer', 'here']), isFalse);
      expect(
        questComplete(journal, [
          'Surah Qaf ayah sixteen stood out clearly today during slow reflection.',
          'It reminded me to stay mindful of accountability and keep my intentions sincere.',
          'I will review more calmly after Fajr and log every hesitation.',
        ]),
        isTrue,
      );
    });
  });
}
