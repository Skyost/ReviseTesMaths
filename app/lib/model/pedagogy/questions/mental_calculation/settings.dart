import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';

/// The mental calculation questions settings.
class MentalCalculationQuestionListSettings extends QuestionListSettings {
  /// The allowed operations.
  final Set<Operation> operations;

  /// The size of the numbers in the questions.
  final Set<NumberSize> numberSizes;

  /// Whether to include negative numbers in the questions.
  final bool allowNegatives;

  /// Include calculations with tenths.
  final bool allowDecimals;

  /// Include occasional two-step calculations.
  final bool allowChains;

  /// Creates a new mental calculation questions settings instance.
  const MentalCalculationQuestionListSettings({
    super.count,
    super.chronometer,
    this.operations = const {
      Operation.plus,
      Operation.minus,
      Operation.multiply,
      Operation.divide,
    },
    this.numberSizes = const {
      NumberSize.small,
      NumberSize.medium,
    },
    this.allowNegatives = false,
    this.allowDecimals = false,
    this.allowChains = true,
  });

  @override
  bool operator ==(Object other) {
    if (other is! MentalCalculationQuestionListSettings) {
      return super == other;
    }
    return identical(this, other) ||
        (count == other.count &&
            chronometer == other.chronometer &&
            setEquals(operations, other.operations) &&
            setEquals(numberSizes, other.numberSizes) &&
            allowNegatives == other.allowNegatives &&
            allowDecimals == other.allowDecimals &&
            allowChains == other.allowChains);
  }

  @override
  int get hashCode => Object.hash(
    count,
    chronometer,
    Object.hashAllUnordered(operations),
    Object.hashAllUnordered(numberSizes),
    allowNegatives,
    allowDecimals,
    allowChains,
  );

  @override
  MentalCalculationQuestionListSettings copyWith({
    int? count,
    bool? chronometer,
    Set<Operation>? operations,
    Set<NumberSize>? numberSizes,
    bool? allowNegatives,
    bool? allowDecimals,
    bool? allowChains,
  }) => MentalCalculationQuestionListSettings(
    count: count ?? this.count,
    chronometer: chronometer ?? this.chronometer,
    operations: operations ?? this.operations,
    numberSizes: numberSizes ?? this.numberSizes,
    allowNegatives: allowNegatives ?? this.allowNegatives,
    allowDecimals: allowDecimals ?? this.allowDecimals,
    allowChains: allowChains ?? this.allowChains,
  );
}

/// The mental calculation allowed operations.
enum Operation {
  /// The plus (+) operation.
  plus(
    jsSymbol: '+',
    latexSymbol: '+',
  ),

  /// The minus (-) operation.
  minus(
    jsSymbol: '-',
    latexSymbol: '-',
  ),

  /// The multiply (*) operation.
  multiply(
    jsSymbol: '*',
    latexSymbol: '\\times',
  ),

  /// The divide (/) operation.
  divide(
    jsSymbol: '/',
    latexSymbol: '\\div',
  );

  /// The JS operation symbol.
  final String jsSymbol;

  /// The LaTeX operation symbol.
  final String latexSymbol;

  /// Creates a new operation instance.
  const Operation({
    required this.jsSymbol,
    required this.latexSymbol,
  });
}

/// The size of the numbers in the mental calculation questions.
enum NumberSize {
  /// Small numbers (1-10).
  small(
    inf: 1,
    sup: 10,
  ),

  /// Medium numbers (10-100).
  medium(
    inf: 10,
    sup: 100,
  ),

  /// Big numbers (100-1000).
  big(
    inf: 100,
    sup: 1000,
  );

  /// The minimum value of the number size.
  final int inf;

  /// The maximum value of the number size.
  final int sup;

  /// Creates a new number size instance.
  const NumberSize({
    required this.inf,
    required this.sup,
  });

  /// Gets the number size from a number.
  static NumberSize? of(num? number) {
    if (number == null) {
      return null;
    }
    for (NumberSize size in NumberSize.values) {
      if (size.accepts(number)) {
        return size;
      }
    }
    return null;
  }

  /// Checks if the number is in the range of the number size.
  bool accepts(num number) => number >= inf && number <= sup;

  /// Generates a random number between [inf] and [sup].
  int generateRandomNumber([Random? random]) {
    random ??= Random();
    return random.nextInt(sup - inf + 1) + inf;
  }
}
