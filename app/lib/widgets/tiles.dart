import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';

/// A tile that opens another screen or starts a series, with a chevron on its end.
class NavigationTile extends StatelessWidget with FTileMixin {
  /// The leading widget, usually an [Icon].
  final Widget prefix;

  /// The title.
  final Widget title;

  /// The subtitle.
  final Widget? subtitle;

  /// The details, displayed before the chevron.
  final Widget? details;

  /// Whether the tile opens the browser instead of a screen of the app.
  final bool external;

  /// Triggered when the tile is pressed. The tile ignores presses when it is `null`.
  final VoidCallback? onPress;

  /// Creates a new navigation tile instance.
  const NavigationTile({
    super.key,
    required this.prefix,
    required this.title,
    this.subtitle,
    this.details,
    this.external = false,
    this.onPress,
  });

  @override
  Widget build(BuildContext context) => FTile(
    prefix: prefix,
    title: title,
    subtitle: subtitle,
    details: details,
    suffix: Icon(external ? FLucideIcons.externalLink : FLucideIcons.chevronRight),
    onPress: onPress,
  );
}

/// How a choice is shown in the correction.
enum ChoiceFeedback {
  /// The expected answer, whether or not it was chosen.
  expected,

  /// A choice of the student that is wrong.
  wrong,

  /// A choice rightly left aside.
  other;

  /// Returns the feedback of a choice.
  static ChoiceFeedback of({required bool selected, required bool expected}) => expected
      ? ChoiceFeedback.expected
      : selected
      ? ChoiceFeedback.wrong
      : ChoiceFeedback.other;

  /// The text color, or `null` for the default one.
  Color? color(BuildContext context) => switch (this) {
    ChoiceFeedback.expected => context.palette.right,
    ChoiceFeedback.wrong => context.palette.wrong,
    ChoiceFeedback.other => null,
  };
}

/// A tile to pick one or several options, with its radio button or checkbox at the start.
/// Screen readers announce a single control with its label and its state.
class ChoiceTile extends StatelessWidget with FTileMixin {
  /// The title.
  final Widget title;

  /// The subtitle.
  final Widget? subtitle;

  /// The trailing widget, usually an [Icon].
  final Widget? suffix;

  /// Whether the option is selected.
  final bool selected;

  /// Whether several options can be selected.
  final bool multiple;

  /// Triggered when the option is pressed.
  final VoidCallback? onPress;

  /// The mark that replaces the control in the correction.
  final ChoiceFeedback? feedback;

  /// Creates a new choice tile instance.
  const ChoiceTile({
    super.key,
    required this.title,
    this.subtitle,
    this.suffix,
    required this.selected,
    this.multiple = false,
    this.onPress,
    this.feedback,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: FTile(
      prefix: switch (feedback) {
        ChoiceFeedback.expected => Icon(FLucideIcons.circleCheck, color: context.palette.right, semanticLabel: 'Réponse attendue'),
        ChoiceFeedback.wrong => Icon(FLucideIcons.circleX, color: context.palette.wrong, semanticLabel: 'Mauvaise réponse'),
        ChoiceFeedback.other => Icon(FLucideIcons.circle, color: context.theme.colors.mutedForeground.withValues(alpha: 0.5)),
        null when multiple => FCheckbox(value: selected, onChange: (_) => onPress?.call()),
        null => FRadio(value: selected, onChange: (_) => onPress?.call()),
      },
      title: title,
      subtitle: subtitle,
      suffix: suffix,
      onPress: feedback == null ? onPress : null,
    ),
  );
}

/// A tile with a switch, that can also be toggled by pressing the tile.
class SwitchTile extends StatelessWidget with FTileMixin {
  /// The leading icon.
  final IconData icon;

  /// The title.
  final Widget title;

  /// The subtitle.
  final Widget? subtitle;

  /// Whether the option is enabled, or `null` while it is loading.
  final bool? value;

  /// Triggered when the option changes.
  final ValueChanged<bool> onChange;

  /// Creates a new switch tile instance.
  const SwitchTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: FTile(
      enabled: value != null,
      prefix: Icon(icon),
      title: title,
      subtitle: subtitle,
      suffix: FSwitch(
        value: value ?? false,
        onChange: onChange,
      ),
      onPress: value == null ? null : () => onChange(!value!),
    ),
  );
}

/// A tile that opens a menu to choose one option, such as the theme.
class SelectMenuTile<T> extends StatelessWidget with FTileMixin {
  /// The title.
  final Widget title;

  /// The options, in display order.
  final List<T> options;

  /// The label of an option.
  final String Function(T option) label;

  /// The icon of an option.
  final IconData Function(T option) icon;

  /// The selected option, or `null` while it is loading.
  final T? value;

  /// The maximum height of the menu.
  final double maxHeight;

  /// Triggered when another option is selected.
  final ValueChanged<T> onChange;

  /// Creates a new select menu tile instance.
  const SelectMenuTile({
    super.key,
    required this.title,
    required this.options,
    required this.label,
    required this.icon,
    required this.value,
    this.maxHeight = double.infinity,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final T? value = this.value;
    return FSelectMenuTile<T>(
      enabled: value != null,
      autoHide: true,
      maxHeight: maxHeight,
      prefix: value == null ? null : Icon(icon(value)),
      title: title,
      subtitle: Text(value == null ? '' : label(value)),
      suffix: const Icon(FLucideIcons.chevronDown),
      selectControl: .lifted(
        value: {?value},
        onChange: (selection) {
          // A lifted Forui menu adds the tapped option to the current set. Keep only the new one.
          final Set<T> next = selection.difference({?value});
          if (next.isNotEmpty) {
            onChange(next.single);
          }
        },
      ),
      menu: [
        for (final T option in options)
          FSelectTile<T>.suffix(
            prefix: Icon(icon(option)),
            title: Text(label(option)),
            value: option,
          ),
      ],
    );
  }
}
