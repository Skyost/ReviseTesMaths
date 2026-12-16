import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/mental_calculation/settings.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:url_launcher/url_launcher.dart';

/// The mental calculation settings sheet.
class QuestionListSettingsSheet extends StatefulWidget {
  /// The scroll controller.
  final ScrollController? scrollController;

  /// The maximum question count.
  final int maxQuestionCount;

  /// The settings instance.
  final QuestionListSettings settings;

  /// Creates a new mental calculation settings sheet instance.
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
  }) => showFSheet<T>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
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
            settings: settings ?? (T == MentalCalculationQuestionListSettings ? const MentalCalculationQuestionListSettings() : const QuestionListSettings()),
          ),
        ),
      ),
    ),
  );
}

/// The mental calculation settings sheet state.
class _QuestionListSettingsSheetState extends State<QuestionListSettingsSheet> {
  /// The settings instance.
  late QuestionListSettings settings = widget.settings.copyWith();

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
                style: context.theme.typography.xl2.copyWith(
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
                style: context.theme.typography.base.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ),
            FutureBuilder(
              future: canLaunchUrl(newQuestionUrl),
              builder: (context, asyncSnapshot) => FButton(
                onPress: asyncSnapshot.data == true ? () => launchUrl(newQuestionUrl) : null,
                prefix: const Icon(FIcons.github),
                child: const Text('Proposer une question'),
              ),
            ),
          ]
        : [
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Text(
                'Paramètres de la série',
                style: context.theme.typography.xl2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.theme.colors.foreground,
                  height: 1.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: _QuestionCountTile(
                slider: settings is MentalCalculationQuestionListSettings,
                initial: settings.count,
                max: widget.maxQuestionCount,
                onChange: changeNumberOfQuestions,
              ),
            ),
            if (settings is MentalCalculationQuestionListSettings) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: _OperationsTile(
                  value: (settings as MentalCalculationQuestionListSettings).operations,
                  onChange: changeOperations,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: _NumberSizesTile(
                  value: (settings as MentalCalculationQuestionListSettings).numberSizes,
                  onChange: changeNumberSizes,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: kSeparatorSize),
                child: FTile(
                  title: const Text('Nombres négatifs'),
                  prefix: const Icon(FIcons.minus),
                  subtitle: const Text('Inclure des nombres et des résultats négatifs'),
                  suffix: FSwitch(
                    value: (settings as MentalCalculationQuestionListSettings).allowNegatives,
                    onChange: toggleNegatives,
                  ),
                  onPress: toggleNegatives,
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize * 2),
              child: settings is MentalCalculationQuestionListSettings
                  ? FTile(
                      title: const Text('Chronomètre'),
                      prefix: const Icon(FIcons.clock),
                      subtitle: const Text('Chronométrer la série de questions'),
                      suffix: FSwitch(
                        value: settings.chronometer,
                        onChange: toggleChronometer,
                      ),
                      onPress: toggleChronometer,
                    )
                  : FSwitch(
                      label: const Text('Chronomètre'),
                      description: const Text('Chronométrer la série de questions'),
                      value: settings.chronometer,
                      onChange: toggleChronometer,
                    ),
            ),
            FButton(
              prefix: const Icon(FIcons.check),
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

  /// Toggles whether to include negatives in the questions.
  void toggleNegatives([bool? value]) => setState(
    () => settings = (settings as MentalCalculationQuestionListSettings).copyWith(
      allowNegatives: value ?? !(settings as MentalCalculationQuestionListSettings).allowNegatives,
    ),
  );

  /// Toggles whether to include a chronometer in the questions.
  void toggleChronometer([bool? value]) => setState(
    () => settings = settings.copyWith(
      chronometer: value ?? !settings.chronometer,
    ),
  );
}

/// The question count tile.
class _QuestionCountTile extends ConsumerStatefulWidget {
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
  ConsumerState<ConsumerStatefulWidget> createState() => _QuestionCountTileState();
}

/// The question count tile state.
class _QuestionCountTileState extends ConsumerState<_QuestionCountTile> {
  /// The operations popover controller.
  FDiscreteSliderController? sliderController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.slider) {
        setState(
          () => sliderController = FDiscreteSliderController(
            selection: FSliderSelection(
              max: (widget.initial - 1) / 19,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.slider
      ? FTile(
          title: const Text('Nombre de questions'),
          prefix: const Icon(FIcons.messageCircleQuestionMark),
          subtitle: sliderController == null
              ? null
              : FSlider(
                  tooltipBuilder: (style, value) => Text(countFromOffset(value).toString()),
                  controller: sliderController,
                  marks: [
                    const FSliderMark(
                      value: 0 / 19,
                      label: Text('1'),
                    ),
                    const FSliderMark(
                      value: 9 / 19,
                      label: Text('10'),
                    ),
                    const FSliderMark(
                      value: 19 / 19,
                      label: Text('20'),
                    ),
                    for (int i = 1; i <= 19; i++)
                      if (![20, 9, 0].contains(i))
                        FSliderMark(
                          value: i / 19,
                          tick: false,
                        ),
                  ],
                  onChange: (value) => widget.onChange?.call(countFromOffset(value.offset.max)),
                ),
        )
      : FTextField(
          label: const Text('Nombre de questions'),
          description: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'min. 1 & max. ${widget.max}',
              textAlign: TextAlign.right,
              style: context.theme.typography.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
            ),
          ),
          initialText: widget.initial.toString(),
          hint: widget.initial.toString(),
          onChange: (value) {
            int? count = int.tryParse(value);
            widget.onChange?.call(count ?? widget.initial);
          },
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
        );

  @override
  void dispose() {
    sliderController?.dispose();
    super.dispose();
  }

  /// Gets the count from the offset.
  int countFromOffset(double offset) => (19 * offset + 1).floor();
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
    popoverController: controller,
    menuAnchor: Alignment.topRight,
    childAnchor: Alignment.bottomRight,
    menu: [
      FItemGroup(
        children: [
          for (Operation operation in Operation.values)
            if (operation != Operation.plus)
              FItem(
                prefix: Icon(iconFromOperation(operation)),
                suffix: widget.value.contains(operation) ? const Icon(FIcons.check) : null,
                title: Text(operationToString(operation)),
                onPress: () => toggleOperation(operation),
              ),
        ],
      ),
    ],
    child: FTile(
      title: const Text('Opérations'),
      prefix: const Icon(FIcons.calculator),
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
                  size: context.theme.typography.sm.fontSize,
                ),
          ],
        ),
      ),
      suffix: const Icon(FIcons.chevronDown),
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
    Operation.plus => FIcons.plus,
    Operation.minus => FIcons.minus,
    Operation.multiply => FIcons.x,
    Operation.divide => FIcons.divide,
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
    popoverController: controller,
    menuAnchor: Alignment.topRight,
    childAnchor: Alignment.bottomRight,
    menu: [
      FItemGroup(
        children: [
          for (NumberSize numberSize in NumberSize.values)
            FItem(
              suffix: widget.value.contains(numberSize) ? const Icon(FIcons.check) : null,
              title: Text(numberSizeToString(numberSize)),
              onPress: widget.value.length <= 1 && numberSize == widget.value.firstOrNull ? null : () => toggleNumberSize(numberSize),
            ),
        ],
      ),
    ],
    child: FTile(
      title: const Text('Taille des nombres'),
      prefix: const Icon(FIcons.arrowUp10),
      subtitle: Text(
        [
          for (NumberSize numberSize in NumberSize.values)
            if (widget.value.contains(numberSize)) numberSizeToString(numberSize),
        ].join(', '),
      ),
      suffix: const Icon(FIcons.chevronDown),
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
