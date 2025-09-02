import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';
import 'package:revise_tes_maths/model/settings/theme.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/memorization_chip.dart';

/// The settings page.
class SettingsPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/settings';

  /// Creates a new settings page instance.
  const SettingsPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: FHeader.nested(
      title: const Text('Paramètres'),
      prefixes: [
        FHeaderAction.back(
          onPress: () => Navigator.pop(context),
        ),
      ],
    ),
    center: false,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: _ChangeThemeTile(),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: _CheckboxSettingsTile(
          provider: enableScoresSettingsEntryProvider,
          icon: FIcons.flame,
          title: const Text('Scores'),
          subtitle: const Text('Activer les ${FlameScore.emoji} et les ${ClapScore.emoji}'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: _CheckboxSettingsTile(
          provider: enableMemorizationChipsSettingsEntryProvider,
          icon: FIcons.lightbulb,
          title: const Text('Pastilles de mémorisation'),
          subtitle: const Text('Activer les pastilles de mémorisation'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () => showFDialog(
              context: context,
              builder: (context, style, animation) => FDialog(
                style: style.call,
                animation: animation,
                direction: Axis.horizontal,
                title: const Text('Pastilles de mémorisation'),
                body: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: math.max(0, MediaQuery.sizeOf(context).height - 186)),
                  child: const SingleChildScrollView(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Les pastilles de mémorisation reposent sur le principe de ',
                          ),
                          TextSpan(
                            text: 'memorisation active',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: ' :\n',
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: MemorizationChipWidget(
                              needsRevision: false,
                            ),
                          ),
                          TextSpan(
                            text: ' Mémorisation satisfaisante.\n',
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: MemorizationChipWidget(
                              needsRevision: true,
                            ),
                          ),
                          TextSpan(
                            text: ' Mémorisation non satisfaisante.\n',
                          ),
                          TextSpan(
                            text: 'Les pastilles de mémorisation s\'actualisent à l\'issue des séries de questions et des bonnes réponses apportées au cours de celles-ci.\n',
                          ),
                          TextSpan(
                            text:
                                'Un mauvais niveau de mémorisation ne signifie qu\'il faut obligatoirement réviser le chapitre ; cela veut simplement dire que les dernières révisions commencent à dater et qu\'il est conseillé de refaire une série de questions dessus pour parfaire la mémorisation.\n',
                          ),
                          TextSpan(
                            text: 'À l\'inverse, un bon niveau de mémorisation ne signifie qu\'il ne reste plus aucun travail à effectuer sur le chapitre.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                actions: [
                  FButton(
                    onPress: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                ],
              ),
            ),
            child: Text(
              'À quoi ça sert ?',
              style: context.theme.typography.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
      _CheckboxSettingsTile(
        provider: autoRefreshCurrentGradeSettingsEntryProvider,
        icon: FIcons.refreshCcw,
        title: const Text('Rafraîchissement automatique'),
        subtitle: const Text('Rafraîchir les questions et les chapitres automatiquement'),
      ),
    ],
  );
}

/// A tile that allows to change a boolean setting.
class _CheckboxSettingsTile<T extends SettingsEntry<bool>> extends ConsumerWidget {
  /// The provider instance.
  final AsyncNotifierProvider<T, bool> provider;

  /// The icon.
  final IconData icon;

  /// The title widget.
  final Widget title;

  /// The subtitle widget.
  final Widget? subtitle;

  /// Creates a new checkbox settings tile instance.
  const _CheckboxSettingsTile({
    super.key,
    required this.provider,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<bool> value = ref.watch(provider);
    return FTile(
      enabled: value is AsyncData<bool>,
      title: title,
      subtitle: subtitle,
      onPress: () => changeValue(ref, value.value),
      prefix: Icon(icon),
      suffix: FSwitch(
        value: value.value == true,
        onChange: (value) => changeValue(ref, value),
      ),
    );
  }

  /// Changes the value of the settings entry.
  void changeValue(WidgetRef ref, bool? value) => ref.read(provider.notifier).changeValue(value == true ? true : false);
}

/// The tile that allows to change the theme.
class _ChangeThemeTile extends ConsumerStatefulWidget {
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ChangeThemeTileState();
}

/// The change theme tile state.
class _ChangeThemeTileState extends ConsumerState<_ChangeThemeTile> with SingleTickerProviderStateMixin<_ChangeThemeTile> {
  /// The popover controller.
  late FPopoverController controller = FPopoverController(vsync: this);

  @override
  Widget build(BuildContext context) {
    AsyncValue<ThemeMode> theme = ref.watch(themeSettingsEntryProvider);
    return FPopoverMenu(
      popoverController: controller,
      menuAnchor: Alignment.topRight,
      childAnchor: Alignment.bottomRight,
      menu: [
        FItemGroup(
          children: [
            for (ThemeMode themeMode in ThemeMode.values)
              FItem(
                prefix: Icon(themeModeToIcon(themeMode)),
                title: Text(themeModeToString(themeMode)),
                onPress: () => changeThemeMode(themeMode),
              ),
          ],
        ),
      ],
      child: FTile(
        enabled: theme is AsyncData<ThemeMode>,
        title: const Text('Thème de l\'application'),
        subtitle: Text(themeModeToString(theme.value)),
        prefix: Icon(themeModeToIcon(theme.value)),
        suffix: const Icon(FIcons.chevronDown),
        onPress: controller.toggle,
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Returns the string corresponding to the theme mode.
  String themeModeToString(ThemeMode? themeMode) => switch (themeMode) {
    ThemeMode.light => 'Lumineux',
    ThemeMode.dark => 'Sombre',
    ThemeMode.system || _ => 'Système',
  };

  /// Returns the icon data corresponding to the theme mode.
  IconData themeModeToIcon(ThemeMode? themeMode) => switch (themeMode) {
    ThemeMode.light => FIcons.sun,
    ThemeMode.dark => FIcons.moon,
    ThemeMode.system || _ => FIcons.eclipse,
  };

  /// Changes the theme mode.
  void changeThemeMode(ThemeMode value) {
    ref.read(themeSettingsEntryProvider.notifier).changeValue(value);
    controller.toggle();
  }
}
