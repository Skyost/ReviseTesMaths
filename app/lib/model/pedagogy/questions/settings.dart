import 'dart:math';

import 'package:equatable/equatable.dart';

/// The question list settings.
class QuestionListSettings extends Equatable {
  /// The default number of questions to generate.
  static const kDefaultCount = 10;

  /// The number of questions to generate.
  final int count;

  /// Whether to include a chronometer in the questions.
  final bool chronometer;

  /// Creates a new questions settings instance.
  const QuestionListSettings({
    int count = kDefaultCount,
    this.chronometer = false,
  }) : count = count < 1 ? 1 : count;

  /// Creates the default settings of a series drawn from [available] questions.
  QuestionListSettings.drawnFrom(int available) : this(count: min(available, kDefaultCount));

  /// Whether the questions are generated on the device, in any number.
  bool get isTraining => false;

  /// The height of the settings sheet, enough to show its titled sections and the start button.
  double get sheetHeight => 460;

  @override
  List<Object?> get props => [count, chronometer];

  /// Creates a new questions settings instance with the given properties.
  QuestionListSettings copyWith({
    int? count,
    bool? chronometer,
  }) => QuestionListSettings(
    count: count ?? this.count,
    chronometer: chronometer ?? this.chronometer,
  );
}
