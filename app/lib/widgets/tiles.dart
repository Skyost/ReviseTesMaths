import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';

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

  /// Triggered when the tile is pressed. The tile ignores presses when it is `null`.
  final VoidCallback? onPress;

  /// Creates a new navigation tile instance.
  const NavigationTile({
    super.key,
    required this.prefix,
    required this.title,
    this.subtitle,
    this.details,
    this.onPress,
  });

  @override
  Widget build(BuildContext context) => FTile(
    prefix: prefix,
    title: title,
    subtitle: subtitle,
    details: details,
    suffix: const Icon(FLucideIcons.chevronRight),
    onPress: onPress,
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
  Widget build(BuildContext context) => FTile(
    enabled: value != null,
    prefix: Icon(icon),
    title: title,
    subtitle: subtitle,
    suffix: FSwitch(
      value: value ?? false,
      onChange: onChange,
    ),
    onPress: value == null ? null : () => onChange(!value!),
  );
}

/// A tile that opens a menu of options, such as the theme or the operations of mental calculation.
/// Its subtitle lists the selected options, or shows their icons when several can be selected.
class SelectMenuTile<T> extends StatelessWidget with FTileMixin {
  /// The leading icon. Defaults to the icon of the first selected option.
  final IconData? icon;

  /// The title.
  final Widget title;

  /// The options, in display order.
  final List<T> options;

  /// The label of an option.
  final String Function(T option) label;

  /// The icon of an option, if any.
  final IconData Function(T option)? optionIcon;

  /// The selected options, or `null` while they are loading.
  final Set<T>? value;

  /// Whether several options can be selected. At least one option stays selected.
  final bool multiple;

  /// Triggered when the selection changes.
  final ValueChanged<Set<T>> onChange;

  /// Creates a new select menu tile instance.
  const SelectMenuTile({
    super.key,
    this.icon,
    required this.title,
    required this.options,
    required this.label,
    this.optionIcon,
    required this.value,
    this.multiple = false,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    List<T> selected = [
      for (T option in options)
        if (value?.contains(option) == true) option,
    ];
    IconData? prefix = icon ?? (selected.isEmpty ? null : optionIcon?.call(selected.first));
    return FSelectMenuTile<T>(
      enabled: value != null,
      autoHide: !multiple,
      prefix: prefix == null ? null : Icon(prefix),
      title: title,
      subtitle: multiple && optionIcon != null
          ? Padding(
              padding: const EdgeInsets.only(top: kSeparatorSize),
              child: Wrap(
                spacing: kSeparatorSize * 2,
                runSpacing: kSeparatorSize,
                children: [
                  for (T option in selected)
                    Icon(
                      optionIcon!(option),
                      size: context.theme.typography.body.sm.fontSize,
                      semanticLabel: label(option),
                    ),
                ],
              ),
            )
          : Text(selected.map(label).join(', ')),
      suffix: const Icon(FLucideIcons.chevronDown),
      selectControl: .lifted(
        value: value ?? {},
        onChange: (selection) {
          // A lifted Forui menu adds the tapped option to the current set.
          // In single-choice mode keep only the new option, regardless of order.
          final next = multiple ? selection : selection.difference(value ?? {});
          if (next.isNotEmpty) {
            onChange(next);
          }
        },
      ),
      menu: [
        for (T option in options)
          FSelectTile<T>.suffix(
            prefix: optionIcon == null ? null : Icon(optionIcon!(option)),
            title: Text(label(option)),
            value: option,
          ),
      ],
    );
  }
}
