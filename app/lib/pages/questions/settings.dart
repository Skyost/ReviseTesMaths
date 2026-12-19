import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/widgets/app_sheet.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/link_button.dart';
import 'package:revise_tes_maths/widgets/sheet_title.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// The question list settings sheet.
class QuestionListSettingsSheet extends StatefulWidget {
  /// The scroll controller.
  final ScrollController? scrollController;

  /// The maximum question count.
  final int maxQuestionCount;

  /// The settings instance.
  final QuestionListSettings settings;

  /// Creates a new question list settings sheet instance.
  const QuestionListSettingsSheet({
    super.key,
    this.scrollController,
    required this.maxQuestionCount,
    required this.settings,
  });

  @override
  State<StatefulWidget> createState() => _QuestionListSettingsSheetState();

  /// Asks the user for the settings for the questions.
  static Future<T?> configure<T extends QuestionListSettings>(
    BuildContext context, {
    required T settings,
    required int maxQuestionCount,
  }) => showAppSheet<T>(
    context,
    sheetHeight: settings.sheetHeight,
    builder: (controller) => QuestionListSettingsSheet(scrollController: controller, maxQuestionCount: maxQuestionCount, settings: settings),
  );
}

/// The question list settings sheet state.
class _QuestionListSettingsSheetState extends State<QuestionListSettingsSheet> {
  /// The settings instance.
  late QuestionListSettings settings = widget.settings;

  @override
  Widget build(BuildContext context) {
    final empty = widget.maxQuestionCount == 0;
    return AppSheet(
      controller: widget.scrollController,
      title: empty ? 'Pas de questions disponibles' : 'Paramètres de la série',
      action: empty ? null : StartSeriesButton(onPress: () => Navigator.pop(context, settings)),
      children: empty
          ? [
              Text(
                'Malheureusement, il n\'y a pas encore de questions de ce type pour ce chapitre 🥺\nN\'hésite pas à en proposer une avec le bouton ci-dessous !',
                style: context.theme.typography.body.md.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
              LinkButton(
                url: newQuestionUrl,
                icon: FLucideIcons.gitPullRequest,
                child: const Text('Proposer une question'),
              ),
            ]
          : [
              QuestionCountTile(
                slider: settings.isTraining,
                initial: settings.count,
                max: widget.maxQuestionCount,
                onChange: changeNumberOfQuestions,
              ),
              if (settings case final FluencyQuestionListSettings fluency)
                _FluencyLevelSelect(
                  level: fluency.level,
                  onChange: (level) => setState(() => settings = fluency.copyWith(level: level)),
                ),
              if (settings case final MentalCalculationQuestionListSettings mental) ...[
                SheetSection(
                  title: 'Opérations',
                  child: _ToggleRow<Operation>(
                    options: Operation.values,
                    value: mental.operations,
                    label: (operation) => operation.label,
                    child: (operation) => Icon(switch (operation) {
                      Operation.plus => FLucideIcons.plus,
                      Operation.minus => FLucideIcons.minus,
                      Operation.multiply => FLucideIcons.x,
                      Operation.divide => FLucideIcons.divide,
                    }),
                    onChange: (operations) => setState(() => settings = mental.copyWith(operations: operations)),
                  ),
                ),
                SheetSection(
                  title: 'Taille des nombres',
                  child: _ToggleRow<NumberSize>(
                    options: NumberSize.values,
                    value: mental.numberSizes,
                    label: (size) => size.label,
                    child: (size) => Text(size.short),
                    onChange: (numberSizes) => setState(() => settings = mental.copyWith(numberSizes: numberSizes)),
                  ),
                ),
                FTileGroup(
                  label: const Text('Difficulté'),
                  children: [
                    SwitchTile(
                      icon: FLucideIcons.minus,
                      title: const Text('Nombres négatifs'),
                      subtitle: const Text('Des nombres et des résultats négatifs', maxLines: 2),
                      value: mental.allowNegatives,
                      onChange: (value) => setState(() => settings = mental.copyWith(allowNegatives: value)),
                    ),
                    SwitchTile(
                      icon: FLucideIcons.decimalsArrowRight,
                      title: const Text('Nombres décimaux'),
                      subtitle: const Text('Des calculs avec des dixièmes', maxLines: 2),
                      value: mental.allowDecimals,
                      onChange: (value) => setState(() => settings = mental.copyWith(allowDecimals: value)),
                    ),
                    SwitchTile(
                      icon: FLucideIcons.parentheses,
                      title: const Text('Calculs enchaînés'),
                      subtitle: const Text('Un calcul en deux étapes toutes les cinq questions', maxLines: 2),
                      value: mental.allowChains,
                      onChange: (value) => setState(() => settings = mental.copyWith(allowChains: value)),
                    ),
                  ],
                ),
              ],
              ChronometerTile(
                value: settings.chronometer,
                onChange: (value) => setState(() => settings = settings.copyWith(chronometer: value)),
              ),
            ],
    );
  }

  /// The URL to report a new question.
  Uri get newQuestionUrl => Uri.parse('$kGithubUrl/issues/new?labels=enhancement&title=${Uri.encodeComponent('Nouvelle question')}');

  /// Changes the number of questions to generate.
  void changeNumberOfQuestions(int count) => setState(
    () => settings = settings.copyWith(
      count: count,
    ),
  );
}

/// Allows to pick a fluency level among the downloaded ones.
class _FluencyLevelSelect extends ConsumerWidget {
  /// The id of the selected level.
  final String? level;

  /// Triggered when the level changes.
  final ValueChanged<String> onChange;

  /// Creates a new fluency level select instance.
  const _FluencyLevelSelect({
    required this.level,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Chapter> levels = ref.watch(fluencyLevelListProvider).value ?? [];
    final Chapter? selected = levels.where((chapter) => chapter.id == level).firstOrNull;
    if (selected == null) {
      return const SizedBox.shrink();
    }
    return SheetSection(
      title: 'Niveau',
      child: FSelect<String>(
        description: selected.description == null ? null : Text(selected.description!),
        contentConstraints: const FAutoWidthPortalConstraints(maxHeight: 360),
        items: {
          for (final Chapter chapter in levels) chapter.name: chapter.id,
        },
        control: .managed(
          initial: level,
          toggleable: false,
          onChange: (level) {
            if (level != null) {
              onChange(level);
            }
          },
        ),
      ),
    );
  }
}

/// Confirms the settings and starts the series.
class StartSeriesButton extends StatelessWidget {
  /// Triggered when the button is pressed.
  final VoidCallback? onPress;

  /// Creates a new start series button instance.
  const StartSeriesButton({super.key, required this.onPress});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: kSeparatorSize),
    child: FButton(
      prefix: const Icon(FLucideIcons.check),
      onPress: onPress,
      child: const Text("C'est parti !"),
    ),
  );
}

/// Allows to time the series.
class ChronometerTile extends StatelessWidget {
  /// Whether the chronometer is enabled.
  final bool value;

  /// Triggered when the value changes.
  final ValueChanged<bool> onChange;

  /// Creates a new chronometer tile instance.

  const ChronometerTile({super.key, required this.value, required this.onChange});

  @override
  Widget build(BuildContext context) => FTileGroup(
    label: const Text('Rythme'),
    children: [
      SwitchTile(
        icon: FLucideIcons.clock,
        title: const Text('Chronomètre'),
        subtitle: const Text('Mesurer la durée de la série', maxLines: 2),
        value: value,
        onChange: onChange,
      ),
    ],
  );
}

/// The question count tile.
class QuestionCountTile extends StatelessWidget {
  /// Whether to use a slider.
  final bool slider;

  /// The initial question count.
  final int initial;

  /// The maximum question count.
  final int max;

  /// Triggered when the question count changes.
  final Function(int)? onChange;

  /// Creates a new question count tile instance.
  const QuestionCountTile({
    super.key,
    this.slider = true,
    required this.initial,
    required this.max,
    this.onChange,
  });

  @override
  Widget build(BuildContext context) => slider && max > 1
      ? FTileGroup(
          label: const Text('Nombre de questions'),
          children: [
            FTile(
              title: FSlider(
                control: .managedDiscrete(
                  initial: FSliderValue(max: (initial.clamp(1, max) - 1) / (max - 1)),
                  onChange: (value) => onChange?.call(countFromOffset(value.max)),
                ),
                semanticFormatterCallback: (value) => countFromOffset(value.max).toString(),
                semanticValueFormatterCallback: (value) => countFromOffset(value).toString(),
                tooltipBuilder: (_, value) => Text(countFromOffset(value).toString()),
                marks: [
                  for (int count = 1; count <= max; count++)
                    FSliderMark(
                      value: (count - 1) / (max - 1),
                      tick: _showMark(count),
                      label: _showMark(count) ? Text(count.toString()) : null,
                    ),
                ],
              ),
            ),
          ],
        )
      : SheetSection(
          title: 'Nombre de questions',
          child: FTextField(
            description: Align(
              alignment: Alignment.centerRight,
              child: HintText(
                'min. 1 & max. $max',
                textAlign: TextAlign.right,
                small: true,
              ),
            ),
            control: .managed(
              initial: TextEditingValue(text: initial.toString()),
              onChange: (value) {
                final int count = int.tryParse(value.text) ?? initial;
                onChange?.call(count.clamp(1, max));
              },
            ),
            hint: initial.toString(),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
        );

  bool _showMark(int count) => count == 1 || count == max ~/ 2 || count == max;

  /// Converts a slider position between zero and one to a count between one and [max].
  int countFromOffset(double offset) => ((max - 1) * offset).round() + 1;
}

/// A row of toggle buttons where several options can be selected. At least one option stays selected.
class _ToggleRow<T> extends StatelessWidget {
  /// The options, in display order.
  final List<T> options;

  /// The selected options.
  final Set<T> value;

  /// The name of an option, read by screen readers.
  final String Function(T option) label;

  /// The content of the button of an option.
  final Widget Function(T option) child;

  /// Triggered when the selection changes.
  final ValueChanged<Set<T>> onChange;

  /// Creates a new toggle row instance.
  const _ToggleRow({
    required this.options,
    required this.value,
    required this.label,
    required this.child,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) => Row(
    spacing: kSeparatorSize,
    children: [
      for (final T option in options)
        Expanded(
          child: Semantics(
            label: label(option),
            toggled: value.contains(option),
            excludeSemantics: true,
            child: FButton(
              variant: .outline,
              selected: value.contains(option),
              onPress: () {
                final Set<T> selection = {...value};
                if (!selection.remove(option)) {
                  selection.add(option);
                }
                if (selection.isNotEmpty) {
                  onChange(selection);
                }
              },
              child: Flexible(
                child: FittedBox(fit: BoxFit.scaleDown, child: child(option)),
              ),
            ),
          ),
        ),
    ],
  );
}
