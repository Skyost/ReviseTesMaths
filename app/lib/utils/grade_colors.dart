import 'package:flutter/painting.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';

/// The selector artwork and the optional grade theme share these three inks.
enum GradeColors {
  sixth(Color(0xffdd3b21), Color(0xffb41812), Color(0xff0069cd)),
  fifth(Color(0xff26afd1), Color(0xff0a83c2), Color(0xfffdcf0a)),
  fourth(Color(0xff30c5c0), Color(0xff0d8f9c), Color(0xffe31f0d)),
  third(Color(0xfff9e508), Color(0xffe9a106), Color(0xffb626a6)),
  second(Color(0xff1279c4), Color(0xff0d61a9), Color(0xfff99214)),
  first(Color(0xff36ba91), Color(0xff249b71), Color(0xffff4bc6)),
  finalYear(Color(0xffff5df1), Color(0xffd102c4), Color(0xfffb8600)),
  firstStmg(Color(0xffff62c0), Color(0xffff465e), Color(0xffffe062)),
  finalStmg(Color(0xfff9b408), Color(0xffe97c06), Color(0xff1c926c));

  final Color background;
  final Color dots;
  final Color text;

  const GradeColors(this.background, this.dots, this.text);
}

/// The API supplies short labels such as 6ème and 1ère STMG.
extension GradeArtwork on Grade {
  static final _label = RegExp(r'^([0-9A-Z])(ème|nde|ère|ale)\s*(.*)$');

  ({String level, String ordinal, String track}) get lettering {
    final match = _label.firstMatch(short);
    return (level: match?[1] ?? short, ordinal: match?[2] ?? '', track: match?[3] ?? '');
  }

  GradeColors get colors {
    final parts = lettering;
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
