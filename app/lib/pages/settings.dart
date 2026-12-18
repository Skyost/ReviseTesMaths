import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/error_reporting.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/reminders/revision_reminders.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/auto_refresh_current_grade.dart';
import 'package:revise_tes_maths/model/settings/enable_error_reporting.dart';
import 'package:revise_tes_maths/model/settings/enable_memorization_chips.dart';
import 'package:revise_tes_maths/model/settings/enable_scores.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';
import 'package:revise_tes_maths/model/settings/revision_reminders.dart';
import 'package:revise_tes_maths/model/settings/theme.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/backup.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/memorization_chip.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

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
    spacing: kSeparatorSize,
    children: [
      _AppearanceTile(
        provider: interfaceStyleProvider,
        title: 'Style de l’interface',
        options: InterfaceStyle.values,
        label: (style) => switch (style) {
          InterfaceStyle.notebook => 'Cahier',
          InterfaceStyle.grade => 'Couleurs de la classe',
        },
        icon: (style) => style == InterfaceStyle.notebook ? FLucideIcons.notebookPen : FLucideIcons.palette,
      ),
      _AppearanceTile(
        provider: themeSettingsEntryProvider,
        title: "Thème de l'application",
        options: ThemeMode.values,
        label: (theme) => switch (theme) {
          ThemeMode.light => 'Lumineux',
          ThemeMode.dark => 'Sombre',
          ThemeMode.system => 'Système',
        },
        icon: (theme) => switch (theme) {
          ThemeMode.light => FLucideIcons.sun,
          ThemeMode.dark => FLucideIcons.moon,
          ThemeMode.system => FLucideIcons.eclipse,
        },
      ),
      _SettingsSwitchTile(
        provider: enableScoresSettingsEntryProvider,
        icon: FLucideIcons.flame,
        title: const Text('Scores'),
        subtitle: const Text('Activer les ${FlameScore.emoji} et les ${ClapScore.emoji}'),
      ),
      _SettingsSwitchTile(
        provider: enableMemorizationChipsSettingsEntryProvider,
        icon: FLucideIcons.lightbulb,
        title: const Text('Pastilles de mémorisation', maxLines: 2),
        subtitle: const Text('Activer les pastilles de mémorisation', maxLines: 2),
      ),
      Align(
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
                    text: 'mémorisation active',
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
                    text: 'Un mauvais niveau de mémorisation ne signifie pas qu\'il faut obligatoirement réviser le chapitre ; cela veut simplement dire que les dernières révisions commencent à dater et qu\'il est conseillé de refaire une série de questions dessus pour parfaire la mémorisation.\n',
                  ),
                  TextSpan(
                    text: 'À l\'inverse, un bon niveau de mémorisation ne signifie pas qu\'il ne reste plus aucun travail à effectuer sur le chapitre.',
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
          child: const HintText(
            'À quoi ça sert ?',
            small: true,
            textAlign: TextAlign.right,
          ),
        ),
      ),
      if (RevisionReminders.isSupported) _RevisionRemindersTile(),
      _SettingsSwitchTile(
        provider: autoRefreshCurrentGradeSettingsEntryProvider,
        icon: FLucideIcons.refreshCcw,
        title: const Text('Rafraîchissement automatique', maxLines: 3),
        subtitle: const Text("Mettre à jour les questions à l'ouverture de l'application", maxLines: 4),
      ),
      if (ref.watch(currentGradeProvider).value != null) _SynchronizeGradeTile(),
      if (ref.watch(errorReportingProvider).isConfigured)
        _SettingsSwitchTile(
          provider: enableErrorReportingSettingsEntryProvider,
          icon: FLucideIcons.bug,
          title: const Text('Rapports d’erreurs'),
          subtitle: const Text('Envoyer des informations techniques pour aider à corriger les bugs.', maxLines: 4),
        ),
      const BackupActions(),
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
        SwitchTile(
          icon: FLucideIcons.bellRing,
          title: const Text('Rappels de révision', maxLines: 3),
          subtitle: const Text('Recevoir une notification quand un chapitre est à réviser', maxLines: 4),
          value: enabled.value,
          onChange: (value) => changeValue(context, ref, value),
        ),
        if (enabled.value == true && hour is AsyncData<int>)
          FSelect<int>(
            label: const Text('Heure des rappels'),
            items: {
              for (int value in kRevisionReminderHours) '$value h': value,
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

/// A switch bound to a boolean setting.
class _SettingsSwitchTile extends ConsumerWidget {
  /// The provider instance.
  final SettingsEntryProvider<bool> provider;

  /// The icon.
  final IconData icon;

  /// The title widget.
  final Widget title;

  /// The subtitle widget.
  final Widget? subtitle;

  /// Creates a new settings switch tile instance.
  const _SettingsSwitchTile({
    required this.provider,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchTile(
    icon: icon,
    title: title,
    subtitle: subtitle,
    value: ref.watch(provider).value,
    onChange: (value) => ref.read(provider.notifier).changeValue(value),
  );
}

/// A single-choice menu backed by a saved enum preference.
class _AppearanceTile<T extends Enum> extends ConsumerWidget {
  final SettingsEntryProvider<T> provider;
  final String title;
  final List<T> options;
  final String Function(T) label;
  final IconData Function(T) icon;

  const _AppearanceTile({required this.provider, required this.title, required this.options, required this.label, required this.icon});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(provider).value;
    return SelectMenuTile<T>(
      title: Text(title),
      options: options,
      label: label,
      optionIcon: icon,
      value: selected == null ? null : {selected},
      onChange: (selection) => ref.read(provider.notifier).changeValue(selection.single),
    );
  }
}
