import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/error_reporting.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/reminders/revision_reminders.dart';
import 'package:revise_tes_maths/model/scores/score.dart';
import 'package:revise_tes_maths/model/settings/entry.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/backup.dart';
import 'package:revise_tes_maths/widgets/progress_sheet.dart';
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
    header: backHeader(context, 'Paramètres'),
    center: false,
    children: [
      FTileGroup(
        label: const Text('Apparence'),
        children: [
          _SettingsSelectTile(
            provider: interfaceStyleProvider,
            title: 'Style de l’interface',
            options: InterfaceStyle.values,
            label: (style) => switch (style) {
              InterfaceStyle.neoBrutalism => 'Néo-brutalisme',
              InterfaceStyle.modern => 'Moderne',
              InterfaceStyle.original => 'Original',
            },
            icon: (style) => switch (style) {
              InterfaceStyle.neoBrutalism => FLucideIcons.notebookPen,
              InterfaceStyle.modern => FLucideIcons.palette,
              InterfaceStyle.original => FLucideIcons.history,
            },
          ),
          _SettingsSelectTile(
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
        ],
      ),
      FTileGroup(
        label: const Text('Ma progression'),
        children: [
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
            subtitle: const Text('Repérer les chapitres à revoir', maxLines: 2),
          ),
          NavigationTile(
            prefix: const Icon(FLucideIcons.circleHelp),
            title: const Text('Comprendre les scores et les pastilles', maxLines: 3),
            onPress: () => showProgressSheet(context),
          ),
        ],
      ),
      if (RevisionReminders.isSupported) _RevisionRemindersSection(),
      FTileGroup(
        label: const Text('Synchronisation'),
        children: [
          _SettingsSwitchTile(
            provider: autoRefreshCurrentGradeSettingsEntryProvider,
            icon: FLucideIcons.refreshCcw,
            title: const Text('Rafraîchissement automatique', maxLines: 3),
            subtitle: const Text("Mettre à jour les questions à l'ouverture de l'application", maxLines: 4),
          ),
          if (ref.watch(currentGradeProvider).value != null) _SynchronizeGradeTile(),
        ],
      ),
      const BackupActions(),
      if (ref.watch(errorReportingProvider).isConfigured)
        FTileGroup(
          label: const Text('Confidentialité'),
          children: [
            _SettingsSwitchTile(
              provider: enableErrorReportingSettingsEntryProvider,
              icon: FLucideIcons.bug,
              title: const Text('Rapports d’erreurs'),
              subtitle: const Text('Envoyer des informations techniques pour aider à corriger les bugs.', maxLines: 4),
            ),
          ],
        ),
    ],
  );
}

/// Allows the student to update the selected grade independently of the startup setting.
class _SynchronizeGradeTile extends ConsumerStatefulWidget with FTileMixin {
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
    final bool result = await ref.read(currentGradeProvider.notifier).refreshGrade();
    if (mounted) {
      setState(() {
        downloading = false;
        success = result;
      });
    }
  }
}

/// Enables the revision reminders once notifications are allowed, and picks their hour.
class _RevisionRemindersSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool> enabled = ref.watch(enableRevisionRemindersSettingsEntryProvider);
    return FTileGroup(
      label: const Text('Notifications'),
      children: [
        SwitchTile(
          icon: FLucideIcons.bellRing,
          title: const Text('Rappels de révision', maxLines: 3),
          subtitle: const Text('Recevoir une notification quand un chapitre est à réviser', maxLines: 4),
          value: enabled.value,
          onChange: (value) => changeValue(context, ref, value),
        ),
        if (enabled.value == true)
          _SettingsSelectTile(
            provider: revisionReminderHourSettingsEntryProvider,
            title: 'Heure des rappels',
            options: kRevisionReminderHours,
            label: (hour) => '$hour h',
            icon: (_) => FLucideIcons.clock,
          ),
      ],
    );
  }

  /// Asks for the notification permission before enabling the reminders.
  Future<void> changeValue(BuildContext context, WidgetRef ref, bool value) async {
    if (value && !await ref.read(revisionRemindersProvider).requestPermission()) {
      if (context.mounted) {
        await showMessageDialog(
          context: context,
          title: const Text('Notifications bloquées'),
          body: const Text('Pour recevoir les rappels, autorise les notifications de Révise tes maths dans les réglages de ton appareil.'),
        );
      }
      return;
    }
    await ref.read(enableRevisionRemindersSettingsEntryProvider.notifier).changeValue(value);
  }
}

/// A switch bound to a boolean setting.
class _SettingsSwitchTile extends ConsumerWidget with FTileMixin {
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

/// A single-choice menu backed by a saved preference.
class _SettingsSelectTile<T extends Object> extends ConsumerWidget with FTileMixin {
  final SettingsEntryProvider<T> provider;
  final String title;
  final List<T> options;
  final String Function(T) label;
  final IconData Function(T) icon;

  const _SettingsSelectTile({required this.provider, required this.title, required this.options, required this.label, required this.icon});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SelectMenuTile<T>(
    title: Text(title),
    options: options,
    label: label,
    icon: icon,
    value: ref.watch(provider).value,
    onChange: (value) => ref.read(provider.notifier).changeValue(value),
  );
}
