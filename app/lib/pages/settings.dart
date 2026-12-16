import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/reminders/revision_reminders.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';
import 'package:revise_tes_maths/model/settings/revision_reminders.dart';
import 'package:revise_tes_maths/model/settings/theme.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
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
          icon: FLucideIcons.flame,
          title: const Text('Scores'),
          subtitle: const Text('Activer les ${FlameScore.emoji} et les ${ClapScore.emoji}'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: _CheckboxSettingsTile(
          provider: enableMemorizationChipsSettingsEntryProvider,
          icon: FLucideIcons.lightbulb,
          title: const Text('Pastilles de mémorisation'),
          subtitle: const Text('Activer les pastilles de mémorisation'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () => showAppDialog<void>(
              context: context,
              title: const Text('Pastilles de mémorisation'),
              body: const Text.rich(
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
                      text: 'Un mauvais niveau de mémorisation ne signifie qu\'il faut obligatoirement réviser le chapitre ; cela veut simplement dire que les dernières révisions commencent à dater et qu\'il est conseillé de refaire une série de questions dessus pour parfaire la mémorisation.\n',
                    ),
                    TextSpan(
                      text: 'À l\'inverse, un bon niveau de mémorisation ne signifie qu\'il ne reste plus aucun travail à effectuer sur le chapitre.',
                    ),
                  ],
                ),
              ),
              actions: [
                FButton(
                  onPress: () => Navigator.pop(context),
                  child: const Text('Fermer'),
                ),
              ],
            ),
            child: Text(
              'À quoi ça sert ?',
              style: context.theme.typography.body.xs.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
      if (RevisionReminders.isSupported)
        Padding(
          padding: const EdgeInsets.only(bottom: kSeparatorSize),
          child: _RevisionRemindersTile(),
        ),
      _CheckboxSettingsTile(
        provider: autoRefreshCurrentGradeSettingsEntryProvider,
        icon: FLucideIcons.refreshCcw,
        title: const Text('Rafraîchissement automatique', maxLines: 3),
        subtitle: const Text("Mettre à jour les questions à l'ouverture de l'application", maxLines: 4),
      ),
      if (ref.watch(currentGradeProvider).value != null)
        Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize),
          child: _SynchronizeGradeTile(),
        ),
    ],
  );
}

/// Allows the student to update the selected grade independently of the startup setting.
class _SynchronizeGradeTile extends ConsumerStatefulWidget {
  @override
  ConsumerState<_SynchronizeGradeTile> createState() => _SynchronizeGradeTileState();
}

/// Reports the result of a manual synchronization without leaving the settings page.
class _SynchronizeGradeTileState extends ConsumerState<_SynchronizeGradeTile> {
  /// Whether a download is in progress.
  bool downloading = false;

  /// The result of the last attempt, if any.
  bool? success;

  @override
  Widget build(BuildContext context) => FTile(
    prefix: downloading ? const FCircularProgress() : const Icon(FLucideIcons.download),
    title: const Text('Synchroniser maintenant', maxLines: 3),
    subtitle: switch (success) {
      true => const Text('Les questions sont à jour.', maxLines: 2),
      false => const Text('La synchronisation a échoué. Les questions déjà téléchargées restent disponibles.', maxLines: 6),
      null => null,
    },
    onPress: downloading ? null : synchronize,
  );

  /// Disables the action until the current download completes.
  Future<void> synchronize() async {
    setState(() {
      downloading = true;
      success = null;
    });
    bool result = await ref.read(currentGradeProvider.notifier).refreshGrade();
    if (mounted) {
      setState(() {
        downloading = false;
        success = result;
      });
    }
  }
}

/// Enables the revision reminders once notifications are allowed, and picks their hour.
class _RevisionRemindersTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<bool> enabled = ref.watch(enableRevisionRemindersSettingsEntryProvider);
    AsyncValue<int> hour = ref.watch(revisionReminderHourSettingsEntryProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kSeparatorSize,
      children: [
        FTile(
          enabled: enabled is AsyncData<bool>,
          prefix: const Icon(FLucideIcons.bellRing),
          title: const Text('Rappels de révision', maxLines: 3),
          subtitle: const Text('Recevoir une notification quand un chapitre est à réviser', maxLines: 4),
          onPress: enabled is AsyncData<bool> ? () => changeValue(context, ref, !enabled.value) : null,
          suffix: FSwitch(
            value: enabled.value == true,
            onChange: (value) => changeValue(context, ref, value),
          ),
        ),
        if (enabled.value == true && hour is AsyncData<int>)
          FSelect<int>(
            label: const Text('Heure des rappels'),
            items: {
              for (int value in RevisionReminderHourSettingsEntry.kHours) '$value h': value,
            },
            control: .managed(
              initial: hour.value,
              toggleable: false,
              onChange: (value) {
                if (value != null) {
                  ref.read(revisionReminderHourSettingsEntryProvider.notifier).changeValue(value);
                }
              },
            ),
          ),
      ],
    );
  }

  /// Asks for the notification permission before enabling the reminders.
  Future<void> changeValue(BuildContext context, WidgetRef ref, bool value) async {
    if (value && !await ref.read(revisionRemindersProvider).requestPermission()) {
      if (context.mounted) {
        await showAppDialog<void>(
          context: context,
          title: const Text('Notifications bloquées'),
          body: const Text('Pour recevoir les rappels, autorise les notifications de Révise tes maths dans les réglages de ton appareil.'),
          actions: [
            FButton(
              onPress: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      }
      return;
    }
    await ref.read(enableRevisionRemindersSettingsEntryProvider.notifier).changeValue(value);
  }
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
      onPress: value is AsyncData<bool> ? () => changeValue(ref, !value.value) : null,
      prefix: Icon(icon),
      suffix: FSwitch(
        value: value.value == true,
        onChange: (value) => changeValue(ref, value),
      ),
    );
  }

  /// Changes the value of the settings entry.
  void changeValue(WidgetRef ref, bool value) => ref.read(provider.notifier).changeValue(value);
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
      control: .managed(controller: controller),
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
        suffix: const Icon(FLucideIcons.chevronDown),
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
    ThemeMode.light => FLucideIcons.sun,
    ThemeMode.dark => FLucideIcons.moon,
    ThemeMode.system || _ => FLucideIcons.eclipse,
  };

  /// Changes the theme mode.
  void changeThemeMode(ThemeMode value) {
    ref.read(themeSettingsEntryProvider.notifier).changeValue(value);
    controller.toggle();
  }
}
