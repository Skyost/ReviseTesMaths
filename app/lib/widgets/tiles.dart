import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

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

/// Merges a tile with its checkbox, radio button or switch, so that screen readers announce
/// a single control with its label and its state.
class MergedTile extends StatelessWidget with FTileMixin {
  /// The tile.
  final FTile child;

  /// Creates a new merged tile instance.
  const MergedTile({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(child: child);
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
  Widget build(BuildContext context) => MergedTile(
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
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final T? value = this.value;
    return FSelectMenuTile<T>(
      enabled: value != null,
      autoHide: true,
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
