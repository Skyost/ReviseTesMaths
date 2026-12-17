import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/fluency.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:url_launcher/url_launcher.dart';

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
    T? settings,
    required int maxQuestionCount,
  }) {
    QuestionListSettings initialSettings = settings ?? _defaultSettings<T>();
    return showFSheet<T>(
      context: context,
      side: FLayout.btt,
      mainAxisMaxRatio: null,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: switch (initialSettings) {
          MentalCalculationQuestionListSettings() => (780 / MediaQuery.sizeOf(context).height).clamp(0.25, 1.0),
          FluencyQuestionListSettings() => (480 / MediaQuery.sizeOf(context).height).clamp(0.25, 1.0),
          _ => 0.5,
        },
        builder: (context, scrollController) => ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: ColoredBox(
            color: context.theme.colors.background,
            child: QuestionListSettingsSheet(
              scrollController: scrollController,
              maxQuestionCount: maxQuestionCount,
              settings: initialSettings,
            ),
          ),
        ),
      ),
    );
  }

  /// Returns the default settings for a series of the given type.
  static QuestionListSettings _defaultSettings<T extends QuestionListSettings>() {
    if (T == MentalCalculationQuestionListSettings) {
      return const MentalCalculationQuestionListSettings();
    }
    if (T == FluencyQuestionListSettings) {
      return const FluencyQuestionListSettings();
    }
    return const QuestionListSettings();
  }
}

/// The question list settings sheet state.
class _QuestionListSettingsSheetState extends State<QuestionListSettingsSheet> {
  /// The settings instance.
  late QuestionListSettings settings = widget.settings.copyWith();

  /// Whether this is a locally generated training series.
  bool get isTraining => settings is MentalCalculationQuestionListSettings || settings is FluencyQuestionListSettings;

  @override
  Widget build(BuildContext context) => ListView(
    controller: widget.scrollController,
    padding: kListPadding,
    shrinkWrap: true,
    children: widget.maxQuestionCount == 0
        ? [
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Text(
                'Pas de questions disponibles',
                style: context.theme.typography.display.xl2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.theme.colors.foreground,
                  height: 1.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
              child: Text(
                'Malheureusement, il n\'y a pas de questions de ce type disponibles pour ce chapitre 🥺\nN\'hésitez pas à faire part de vos suggestions via le bouton ci-dessous !',
                style: context.theme.typography.body.md.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ),
            FutureBuilder(
              future: canLaunchUrl(newQuestionUrl),
              builder: (context, asyncSnapshot) => FButton(
                onPress: asyncSnapshot.data == true ? () => launchUrl(newQuestionUrl) : null,
                prefix: const Icon(FLucideIcons.gitPullRequest),
                child: const Text('Proposer une question'),
              ),
            ),
          ]
        : [
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Text(
                'Paramètres de la série',
                style: context.theme.typography.display.xl2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.theme.colors.foreground,
                  height: 1.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: _QuestionCountTile(
                slider: isTraining,
                initial: settings.count,
                max: widget.maxQuestionCount,
                onChange: changeNumberOfQuestions,
              ),
            ),
            if (settings case FluencyQuestionListSettings fluency)
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
                child: _FluencyLevelSelect(
                  level: fluency.level,
                  onChange: (level) => setState(() => settings = fluency.copyWith(level: level)),
                ),
              ),
            if (settings case MentalCalculationQuestionListSettings mental) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: _OperationsTile(
                  value: mental.operations,
                  onChange: changeOperations,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: _NumberSizesTile(
                  value: mental.numberSizes,
                  onChange: changeNumberSizes,
                ),
              ),
              _OptionTile(
                icon: FLucideIcons.minus,
                title: 'Nombres négatifs',
                subtitle: 'Inclure des nombres et des résultats négatifs',
                value: mental.allowNegatives,
                onChange: (value) => setState(() => settings = mental.copyWith(allowNegatives: value)),
              ),
              _OptionTile(
                icon: FLucideIcons.decimalsArrowRight,
                title: 'Nombres décimaux',
                subtitle: 'Inclure des calculs avec des dixièmes',
                value: mental.allowDecimals,
                onChange: (value) => setState(() => settings = mental.copyWith(allowDecimals: value)),
              ),
              _OptionTile(
                icon: FLucideIcons.parentheses,
                title: 'Calculs enchaînés',
                subtitle: 'Un calcul en deux étapes toutes les cinq questions',
                value: mental.allowChains,
                onChange: (value) => setState(() => settings = mental.copyWith(allowChains: value)),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
              child: isTraining
                  ? _OptionTile(
                      icon: FLucideIcons.clock,
                      title: 'Chronomètre',
                      subtitle: 'Chronométrer la série de questions',
                      value: settings.chronometer,
                      onChange: toggleChronometer,
                    )
                  : FSwitch(
                      label: const Text('Chronomètre'),
                      description: const Text('Chronométrer la série de questions'),
                      value: settings.chronometer,
                      onChange: toggleChronometer,
                    ),
            ),
            FButton(
              prefix: const Icon(FLucideIcons.check),
              onPress: () => Navigator.pop(context, settings),
              child: const Text('C\'est parti !'),
            ),
          ],
  );

  /// The URL to report a new question.
  Uri get newQuestionUrl => Uri.parse('$kGithubUrl/issues/new?labels=enhancement&title=${Uri.encodeComponent('Nouvelle question')}');

  /// Changes the number of questions to generate.
  void changeNumberOfQuestions(int count) => setState(
    () => settings = settings.copyWith(
      count: count,
    ),
  );

  /// Changes the operations to use.
  void changeOperations(Set<Operation> operations) => setState(
    () => settings = (settings as MentalCalculationQuestionListSettings).copyWith(
      operations: operations,
    ),
  );

  /// Changes the number sizes to use.
  void changeNumberSizes(Set<NumberSize> numberSizes) => setState(
    () => settings = (settings as MentalCalculationQuestionListSettings).copyWith(
      numberSizes: numberSizes,
    ),
  );

  /// Toggles whether to include a chronometer in the questions.
  void toggleChronometer([bool? value]) => setState(
    () => settings = settings.copyWith(
      chronometer: value ?? !settings.chronometer,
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
    List<Chapter> levels = ref.watch(fluencyLevelListProvider).value ?? [];
    Chapter? selected = levels.where((chapter) => chapter.id == level).firstOrNull;
    if (selected == null) {
      return const SizedBox.shrink();
    }
    return FSelect<String>(
      label: const Text('Niveau'),
      description: selected.description == null ? null : Text(selected.description!),
      contentConstraints: const FAutoWidthPortalConstraints(maxHeight: 360),
      items: {
        for (Chapter chapter in levels) chapter.name: chapter.id,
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
    );
  }
}

/// A switch that can also be toggled by pressing its tile.
class _OptionTile extends StatelessWidget {
  /// The option icon.
  final IconData icon;

  /// The option title.
  final String title;

  /// The option description.
  final String subtitle;

  /// Whether the option is enabled.
  final bool value;

  /// Triggered when the option changes.
  final ValueChanged<bool> onChange;

  /// Creates a new option tile instance.
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: kSeparatorSize),
    child: FTile(
      prefix: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 2),
      suffix: FSwitch(
        value: value,
        onChange: onChange,
      ),
      onPress: () => onChange(!value),
    ),
  );
}

/// The question count tile.
class _QuestionCountTile extends StatelessWidget {
  /// Whether to use a slider.
  final bool slider;

  /// The initial question count.
  final int initial;

  /// The maximum question count.
  final int max;

  /// Triggered when the question count changes.
  final Function(int)? onChange;

  /// Creates a new question count tile instance.
  const _QuestionCountTile({
    this.slider = true,
    required this.initial,
    required this.max,
    this.onChange,
  });

  @override
  Widget build(BuildContext context) => slider && max > 1
      ? FTile(
          title: const Text('Nombre de questions'),
          prefix: const Icon(FLucideIcons.messageCircleQuestionMark),
          subtitle: FSlider(
            control: .managedDiscrete(
              initial: FSliderValue(max: (initial.clamp(1, max) - 1) / (max - 1)),
              onChange: (value) => onChange?.call(countFromOffset(value.max)),
            ),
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
        )
      : FTextField(
          label: const Text('Nombre de questions'),
          description: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'min. 1 & max. $max',
              textAlign: TextAlign.right,
              style: context.theme.typography.body.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
            ),
          ),
          control: .managed(
            initial: TextEditingValue(text: initial.toString()),
            onChange: (value) {
              final count = int.tryParse(value.text) ?? initial;
              onChange?.call(count.clamp(1, max));
            },
          ),
          hint: initial.toString(),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
        );

  bool _showMark(int count) => count == 1 || count == max ~/ 2 || count == max;

  int countFromOffset(double offset) => ((max - 1) * offset).round() + 1;
}

/// The operations tile.
class _OperationsTile extends ConsumerStatefulWidget {
  /// The initial operations.
  final Set<Operation> value;

  /// Triggered when the operations change.
  final Function(Set<Operation>)? onChange;

  /// Creates a new operations tile instance.
  const _OperationsTile({
    this.value = const {},
    this.onChange,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _OperationsTileState();
}

/// The operations tile state.
class _OperationsTileState extends ConsumerState<_OperationsTile> with SingleTickerProviderStateMixin<_OperationsTile> {
  /// The operations popover controller.
  late FPopoverController controller = FPopoverController(vsync: this);

  @override
  Widget build(BuildContext context) => FPopoverMenu(
    control: .managed(controller: controller),
    menuAnchor: Alignment.topRight,
    childAnchor: Alignment.bottomRight,
    menu: [
      FItemGroup(
        children: [
          for (Operation operation in Operation.values)
            FItem(
              prefix: Icon(iconFromOperation(operation)),
              suffix: widget.value.contains(operation) ? const Icon(FLucideIcons.check) : null,
              title: Text(operationToString(operation)),
              onPress: widget.value.length == 1 && widget.value.contains(operation) ? null : () => toggleOperation(operation),
            ),
        ],
      ),
    ],
    child: FTile(
      title: const Text('Opérations'),
      prefix: const Icon(FLucideIcons.calculator),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: kSeparatorSize),
        child: Wrap(
          spacing: kSeparatorSize * 2,
          runSpacing: kSeparatorSize,
          children: [
            for (Operation operation in Operation.values)
              if (widget.value.contains(operation))
                Icon(
                  iconFromOperation(operation),
                  size: context.theme.typography.body.sm.fontSize,
                ),
          ],
        ),
      ),
      suffix: const Icon(FLucideIcons.chevronDown),
      onPress: controller.toggle,
    ),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Toggles the [operation].
  void toggleOperation(Operation operation) => widget.onChange?.call(
    widget.value.contains(operation)
        ? {
            for (Operation op in widget.value)
              if (op != operation) op,
          }
        : {
            ...widget.value,
            operation,
          },
  );

  /// Gets the operation string label.
  String operationToString(Operation operation) => switch (operation) {
    Operation.plus => 'Additions',
    Operation.minus => 'Soustractions',
    Operation.multiply => 'Multiplications',
    Operation.divide => 'Divisions',
  };

  /// Gets the operation icon.
  IconData iconFromOperation(Operation operation) => switch (operation) {
    Operation.plus => FLucideIcons.plus,
    Operation.minus => FLucideIcons.minus,
    Operation.multiply => FLucideIcons.x,
    Operation.divide => FLucideIcons.divide,
  };
}

/// The number size tile.
class _NumberSizesTile extends ConsumerStatefulWidget {
  /// The initial operations.
  final Set<NumberSize> value;

  /// Triggered when the number sizes change.
  final Function(Set<NumberSize>)? onChange;

  /// Creates a new number sizes tile instance.
  const _NumberSizesTile({
    this.value = const {},
    this.onChange,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _NumberSizesTileState();
}

/// The number size tile state.
class _NumberSizesTileState extends ConsumerState<_NumberSizesTile> with SingleTickerProviderStateMixin<_NumberSizesTile> {
  /// The number size popover controller.
  late FPopoverController controller = FPopoverController(vsync: this);

  @override
  Widget build(BuildContext context) => FPopoverMenu(
    control: .managed(controller: controller),
    menuAnchor: Alignment.topRight,
    childAnchor: Alignment.bottomRight,
    menu: [
      FItemGroup(
        children: [
          for (NumberSize numberSize in NumberSize.values)
            FItem(
              suffix: widget.value.contains(numberSize) ? const Icon(FLucideIcons.check) : null,
              title: Text(numberSizeToString(numberSize)),
              onPress: widget.value.length <= 1 && numberSize == widget.value.firstOrNull ? null : () => toggleNumberSize(numberSize),
            ),
        ],
      ),
    ],
    child: FTile(
      title: const Text('Taille des nombres'),
      prefix: const Icon(FLucideIcons.arrowUp10),
      subtitle: Text(
        [
          for (NumberSize numberSize in NumberSize.values)
            if (widget.value.contains(numberSize)) numberSizeToString(numberSize),
        ].join(', '),
      ),
      suffix: const Icon(FLucideIcons.chevronDown),
      onPress: controller.toggle,
    ),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Toggles the [numberSize].
  void toggleNumberSize(NumberSize numberSize) => widget.onChange?.call(
    widget.value.contains(numberSize)
        ? {
            for (NumberSize size in widget.value)
              if (size != numberSize) size,
          }
        : {
            ...widget.value,
            numberSize,
          },
  );

  /// Gets the number size label.
  String numberSizeToString(NumberSize numberSize) => switch (numberSize) {
    NumberSize.small => 'Petits nombres',
    NumberSize.medium => 'Nombres moyens',
    NumberSize.big => 'Grands nombres',
  };
}
