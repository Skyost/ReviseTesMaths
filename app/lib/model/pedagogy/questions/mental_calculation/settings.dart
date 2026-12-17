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
  bool get isTraining => true;

  @override
  double get sheetHeight => 860;

  @override
  List<Object?> get props => [...super.props, operations, numberSizes, allowNegatives, allowDecimals, allowChains];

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

/// The mental calculation allowed operations, in the order used by the `chains` exercises.
enum Operation {
  /// The plus (+) operation.
  plus(label: 'Additions'),

  /// The minus (-) operation.
  minus(label: 'Soustractions'),

  /// The multiply (*) operation.
  multiply(label: 'Multiplications'),

  /// The divide (/) operation.
  divide(label: 'Divisions');

  /// The name shown in the series settings.
  final String label;

  /// Creates a new operation instance.
  const Operation({
    required this.label,
  });
}

/// The size of the numbers in the mental calculation questions, in the order used by the exercises.
enum NumberSize {
  /// Small numbers (1-10).
  small(label: 'Petits nombres', short: 'Petits'),

  /// Medium numbers (10-100).
  medium(label: 'Nombres moyens', short: 'Moyens'),

  /// Big numbers (100-1000).
  big(label: 'Grands nombres', short: 'Grands');

  /// The name read by screen readers.
  final String label;

  /// The name shown on the toggle button of the series settings.
  final String short;

  /// Creates a new number size instance.
  const NumberSize({
    required this.label,
    required this.short,
  });
}
