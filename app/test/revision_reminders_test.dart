import 'package:flutter_test/flutter_test.dart';
import 'package:revise_tes_maths/model/memorization_level/memorization_level.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/reminders/revision_reminders.dart';

/// Checks which days the revision reminders are shown and what they say.
void main() {
  Chapter chapter(String id) => Chapter(gradeId: 'seconde', id: id, name: 'Chapitre $id', iconCodePoint: 0);
  MemorizationLevel level(String id, DateTime due) => MemorizationLevel(gradeId: 'seconde', chapterId: id, newRevisionDueDate: due);

  final DateTime now = DateTime(2026, 12, 16, 10);
  final List<Chapter> chapters = [
    for (final String id in ['a', 'b', 'c', 'd', 'e']) chapter(id),
  ];

  test('chapters due the same day share a single reminder at the chosen hour', () {
    final List<RevisionReminder> reminders = planRevisionReminders(
      chapters: chapters,
      levels: {
        'a': level('a', DateTime(2026, 12, 23, 9)),
        'b': level('b', DateTime(2026, 12, 23, 15)),
        'c': level('c', DateTime(2026, 12, 17, 8)),
      },
      hour: 17,
      now: now,
    );
    expect(reminders.map((reminder) => reminder.date), [DateTime(2026, 12, 17, 17), DateTime(2026, 12, 23, 17)]);
    expect(reminders.first.body, 'Une petite série sur « Chapitre c » pour ne pas oublier ?');
    expect(reminders.last.body, '2 chapitres sont à réviser : « Chapitre a » et « Chapitre b »');
  });

  test('a chapter due after the reminder hour is announced the next day', () {
    final List<RevisionReminder> reminders = planRevisionReminders(
      chapters: chapters,
      levels: {'a': level('a', DateTime(2026, 12, 20, 18, 30))},
      hour: 17,
      now: now,
    );
    expect(reminders.single.date, DateTime(2026, 12, 21, 17));
  });

  test('A pending reminder survives a restart after the chapter becomes due', () {
    for (final due in [DateTime(2026, 12, 16, 10), DateTime(2026, 12, 15, 19)]) {
      List<RevisionReminder> plan(int hour) => planRevisionReminders(
        chapters: chapters,
        levels: {'a': level('a', due)},
        hour: 17,
        now: DateTime(2026, 12, 16, hour),
      );
      expect(plan(8).single.date, DateTime(2026, 12, 16, 17));
      expect(plan(12).single.date, DateTime(2026, 12, 16, 17));
      expect(plan(17), isEmpty);
      expect(plan(18), isEmpty);
    }
  });

  test('Chapters with past reminders, never revised or out of the grade are skipped', () {
    final List<RevisionReminder> reminders = planRevisionReminders(
      chapters: chapters,
      levels: {
        'a': level('a', DateTime(2026, 12, 1)),
        'z': level('z', DateTime(2026, 12, 30)),
        // The reminder was scheduled for this morning at 8.
        'b': level('b', DateTime(2026, 12, 16, 7)),
      },
      hour: 8,
      now: now,
    );
    expect(reminders, isEmpty);
  });

  test('long lists are shortened and the number of reminders is capped', () {
    final Map<String, MemorizationLevel> levels = {for (final Chapter c in chapters) c.id: level(c.id, DateTime(2026, 12, 18, 7))};
    final RevisionReminder reminder = planRevisionReminders(chapters: chapters, levels: levels, hour: 18, now: now).single;
    expect(reminder.body, '5 chapitres sont à réviser : « Chapitre a », « Chapitre b », « Chapitre c »…');

    final List<Chapter> many = [for (int i = 0; i < 100; i++) chapter('$i')];
    expect(
      planRevisionReminders(
        chapters: many,
        levels: {for (int i = 0; i < 100; i++) '$i': level('$i', DateTime(2027, 1, 1 + i, 7))},
        hour: 18,
        now: now,
      ),
      hasLength(RevisionReminders.kMaxScheduled),
    );
  });
}
