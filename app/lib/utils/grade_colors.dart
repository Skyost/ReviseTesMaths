import 'package:flutter/painting.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';

/// The selector artwork and the optional grade theme share these three inks.
enum GradeColors {
  /// The palette for sixième.
  sixth(Color(0xffdd3b21), Color(0xffb41812), Color(0xff0069cd)),

  /// The palette for cinquième.
  fifth(Color(0xff26afd1), Color(0xff0a83c2), Color(0xfffdcf0a)),

  /// The palette for quatrième.
  fourth(Color(0xff30c5c0), Color(0xff0d8f9c), Color(0xffe31f0d)),

  /// The palette for troisième.
  third(Color(0xfff9e508), Color(0xffe9a106), Color(0xffb626a6)),

  /// The palette for seconde, also used for unrecognized labels.
  second(Color(0xff1279c4), Color(0xff0d61a9), Color(0xfff99214)),

  /// The palette for première.
  first(Color(0xff36ba91), Color(0xff249b71), Color(0xffff4bc6)),

  /// The palette for terminale.
  finalYear(Color(0xffff5df1), Color(0xffd102c4), Color(0xfffb8600)),

  /// The palette for première STMG.
  firstStmg(Color(0xffff62c0), Color(0xffff465e), Color(0xffffe062)),

  /// The palette for terminale STMG.
  finalStmg(Color(0xfff9b408), Color(0xffe97c06), Color(0xff1c926c));

  /// The base color of the grade card and the accent of the modern style.
  final Color background;

  /// The ink of the halftone behind the grade label.
  final Color dots;

  /// The fill of the outlined grade lettering.
  final Color text;

  const GradeColors(this.background, this.dots, this.text);
}

/// The API supplies short labels such as 6ème and 1ère STMG.
extension GradeArtwork on Grade {
  static final _label = RegExp(r'^([0-9A-Z])(ème|nde|ère|ale)\s*(.*)$');

  /// Splits the short label into a level, a superscript ordinal and an optional track.
  ({String level, String ordinal, String track}) get lettering {
    final RegExpMatch? match = _label.firstMatch(short);
    return (level: match?[1] ?? short, ordinal: match?[2] ?? '', track: match?[3] ?? '');
  }

  /// The palette for this grade and track.
  GradeColors get colors {
    final ({String level, String ordinal, String track}) parts = lettering;
    return switch (parts.level) {
      '6' => GradeColors.sixth,
      '5' => GradeColors.fifth,
      '4' => GradeColors.fourth,
      '3' => GradeColors.third,
      '1' => parts.track.isEmpty ? GradeColors.first : GradeColors.firstStmg,
      'T' => parts.track.isEmpty ? GradeColors.finalYear : GradeColors.finalStmg,
      _ => GradeColors.second,
    };
  }
}
