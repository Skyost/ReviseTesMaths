import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show Characters;
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/model/stats.dart';
import 'package:revise_tes_maths_questions/question.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A portable deck has no database identifiers. Importing it always creates a copy.
class DeckBackup {
  final String name;
  final List<ChapterQuestion> questions;

  const DeckBackup._(this.name, this.questions);

  factory DeckBackup.fromJson(Map<String, dynamic> json) {
    String name = json['name'];
    if (name.trim().isEmpty || Characters(name).length > CustomDeck.kMaxNameLength) {
      throw const FormatException('Nom de série incorrect.');
    }
    return DeckBackup._(name, [for (final item in json['questions'] as List) _readQuestion(item)]);
  }

  /// Accept only the four types written by the editor. LaTeX is always literal.
  static ChapterQuestion _readQuestion(Map<String, dynamic> json) {
    if (json.keys.any(const {'variables', 'conditions', 'parameters', 'figure', 'fillBlank', 'decimalOnly'}.contains)) {
      throw const FormatException('Question personnalisée non prise en charge.');
    }
    ChapterQuestion question = ChapterQuestion.parse('', json, strict: true);
    bool filled(String text) => text.trim().isNotEmpty;
    bool validRows(Iterable<String> rows) => rows.length >= 2 && rows.length <= CustomQuestion.kMaxRows && rows.every(filled) && rows.map((row) => row.trim()).toSet().length == rows.length;
    bool valid = switch (question) {
      ChoiceQuestion(:final choices, :final answers) => validRows(choices) && answers.isNotEmpty && answers.every((answer) => answer >= 1 && answer <= choices.length),
      AssociationQuestion(:final associations) => validRows(associations.keys) && validRows(associations.values),
      InputQuestion(:final answer) => filled(answer),
      YesNoQuestion() => true,
      _ => false,
    };
    if (!valid || !filled(question.text)) {
      throw const FormatException('Question personnalisée incorrecte.');
    }
    question.checkDraw((text) => text);
    return question;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'questions': [for (ChapterQuestion question in questions) question.toJson()],
  };
}

/// A full backup replaces personal data. A single shared deck never contains progress.
class AppBackup {
  static const int maxBytes = 16 * 1024 * 1024;
  static const String _format = 'fr.skyost.revisetesmaths';

  final List<DeckBackup> decks;
  final List<DriftMemorizationLevel> revisions;
  final Map<String, Object>? _preferences;

  bool get isFull => _preferences != null;

  const AppBackup._(this.decks, this.revisions, this._preferences);

  /// No grade download, startup state or notification permission is transferred.
  static Future<AppBackup> create(AppDatabase database, SharedPreferencesWithCache preferences, {int? deckId}) => database.transaction(() async {
    final query = database.select(database.customDeckTable)..orderBy([(row) => OrderingTerm.asc(row.id)]);
    final questions = database.select(database.customQuestionTable)..orderBy([(row) => OrderingTerm.asc(row.createdAt), (row) => OrderingTerm.asc(row.id)]);
    if (deckId != null) {
      query.where((row) => row.id.equals(deckId));
      questions.where((row) => row.deckId.equals(deckId));
    }
    Map<int, List<ChapterQuestion>> byDeck = {};
    for (final row in await questions.get()) {
      byDeck.putIfAbsent(row.deckId, () => []).add(DeckBackup._readQuestion(row.data));
    }
    List<DeckBackup> decks = [for (final deck in await query.get()) DeckBackup._(deck.name, byDeck[deck.id] ?? [])];
    if (deckId != null) {
      return AppBackup._([decks.single], [], null);
    }
    return AppBackup._(decks, await database.select(database.memorizationLevelTable).get(), _readPreferences(preferences));
  });

  Uint8List encode() {
    Uint8List bytes = utf8.encode(
      jsonEncode({
        'format': _format,
        'version': 1,
        'type': isFull ? 'backup' : 'deck',
        'decks': [for (DeckBackup deck in decks) deck.toJson()],
        if (isFull) ...{
          'revisions': [for (final row in revisions) row.toJson()],
          'preferences': _preferences,
        },
      }),
    );
    if (bytes.length > maxBytes) {
      throw const FormatException('Sauvegarde trop volumineuse.');
    }
    return bytes;
  }

  /// Decode and validate the entire document before offering to replace anything.
  factory AppBackup.decode(Uint8List bytes) {
    if (bytes.length > maxBytes) {
      throw const FormatException('Fichier trop volumineux.');
    }
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json case {'format': _format, 'version': 1, 'type': String type, 'decks': List items}) {
        List<DeckBackup> decks = [for (final item in items) DeckBackup.fromJson(item)];
        if (type == 'deck' && decks.length == 1) {
          return AppBackup._(decks, [], null);
        }
        if (type == 'backup') {
          Set<(String, String)> ids = {};
          List<DriftMemorizationLevel> revisions = [];
          for (final row in json['revisions'] as List) {
            final level = DriftMemorizationLevel.fromJson(row);
            if (level.gradeId.isEmpty || level.chapterId.isEmpty || !ids.add((level.gradeId, level.chapterId))) {
              throw const FormatException('Échéance incorrecte.');
            }
            revisions.add(level);
          }
          return AppBackup._(decks, revisions, _validatePreferences(json['preferences']));
        }
      }
    } on TypeError {
      throw const FormatException('Données incorrectes.');
    } on ArgumentError {
      throw const FormatException('Valeur incorrecte.');
    }
    throw const FormatException('Format inconnu.');
  }

  static Map<String, Object> _readPreferences(SharedPreferencesWithCache preferences) => {
    for (Setting setting in kBackedUpSettings) setting.key: setting.toPreference(setting.read(preferences)),
    ClapScore.key: preferences.getJson(ClapScore.key) ?? {Score.valueKey: 0},
    FlameScore.key: preferences.getJson(FlameScore.key) ?? {Score.valueKey: 0, FlameScore.lastDateKey: null},
    StatsNotifier.key: {Stats.lastRevisionDateKey: preferences.getJson(StatsNotifier.key)?[Stats.lastRevisionDateKey]},
  };

  static Map<String, Object> _validatePreferences(Map<String, dynamic> data) {
    Map<String, Object> settings = {};
    for (Setting setting in kBackedUpSettings) {
      // Backups predating the style selector keep the installation's current style.
      if (setting == interfaceStyleSetting && !data.containsKey(setting.key)) {
        continue;
      }
      Object? value = setting.fromPreference(data[setting.key]);
      if (value == null) {
        throw FormatException('Réglage incorrect (${setting.key}).');
      }
      settings[setting.key] = setting.toPreference(value);
    }
    Map<String, dynamic> score = data[ClapScore.key];
    Map<String, dynamic> streak = data[FlameScore.key];
    Map<String, dynamic> stats = data[StatsNotifier.key];
    int claps = score[Score.valueKey];
    int flames = streak[Score.valueKey];
    int? lastDate = streak[FlameScore.lastDateKey];
    int? revision = stats[Stats.lastRevisionDateKey];
    if (claps < 0 || flames < 0) {
      throw const FormatException('Scores incorrects.');
    }
    for (int date in [?lastDate, ?revision]) {
      DateTime.fromMillisecondsSinceEpoch(date);
    }
    return {
      ...settings,
      ClapScore.key: {Score.valueKey: claps},
      FlameScore.key: {Score.valueKey: flames, FlameScore.lastDateKey: lastDate},
      StatsNotifier.key: {Stats.lastRevisionDateKey: revision},
    };
  }

  /// Keep the synchronization date of the local question bank.
  static Future<void> _writePreferences(SharedPreferencesWithCache preferences, Map<String, Object> data) async {
    for (final MapEntry(:key, :value) in data.entries) {
      await preferences.setValue(key, key == StatsNotifier.key ? {...?preferences.getJson(key), ...value as Map<String, dynamic>} : value);
    }
  }

  /// Keep database writes in a single transaction. Restore the previous preferences
  /// if writing them or committing the database fails.
  Future<void> restore(AppDatabase database, SharedPreferencesWithCache preferences) async {
    Map<String, Object>? previous;
    try {
      await database.transaction(() async {
        if (isFull) {
          await database.delete(database.customQuestionTable).go();
          await database.delete(database.customDeckTable).go();
          await database.delete(database.memorizationLevelTable).go();
          await database.batch((batch) => batch.insertAll(database.memorizationLevelTable, revisions));
        }
        for (DeckBackup deck in decks) {
          int id = await database.customQuestionDao.createDeck(deck.name);
          await database.batch(
            (batch) => batch.insertAll(database.customQuestionTable, [
              for (ChapterQuestion question in deck.questions) CustomQuestionTableCompanion.insert(deckId: id, data: question.toJson()),
            ]),
          );
        }
        if (_preferences != null) {
          previous = _readPreferences(preferences);
          await _writePreferences(preferences, _preferences);
        }
      });
    } catch (_) {
      if (previous != null) {
        await _writePreferences(preferences, previous!);
      }
      rethrow;
    }
  }
}
