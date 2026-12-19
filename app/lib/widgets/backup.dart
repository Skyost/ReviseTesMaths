import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/model/backup.dart';
import 'package:revise_tes_maths/model/database.dart';
import 'package:revise_tes_maths/model/preferences.dart';
import 'package:revise_tes_maths/widgets/app_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The native file picker handles both local storage and the user's file providers.
class BackupActions extends ConsumerStatefulWidget {
  /// In a deck, only offer to export that deck, without scores or settings.
  final int? deckId;

  /// Offers full backup and restore, or just export for [deckId].
  const BackupActions({super.key, this.deckId});

  @override
  ConsumerState<BackupActions> createState() => _BackupActionsState();
}

class _BackupActionsState extends ConsumerState<BackupActions> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    if (widget.deckId != null) {
      return FButton(
        variant: .outline,
        prefix: const Icon(FLucideIcons.upload),
        onPress: busy ? null : () => run(exportFile),
        child: const Text('Exporter la série'),
      );
    }
    return FTileGroup(
      label: const Text('Mes données'),
      children: [
        FTile(
          prefix: const Icon(FLucideIcons.upload),
          title: const Text('Exporter mes données', maxLines: 2),
          subtitle: const Text('Séries personnalisées, scores, révisions et réglages', maxLines: 4),
          onPress: busy ? null : () => run(exportFile),
        ),
        FTile(
          prefix: const Icon(FLucideIcons.download),
          title: const Text('Importer un fichier', maxLines: 2),
          subtitle: const Text('Ajouter une série ou restaurer une sauvegarde', maxLines: 4),
          onPress: busy ? null : () => run(importFile),
        ),
      ],
    );
  }

  /// A cancellation in the system picker or confirmation dialog is silent.
  Future<void> run(Future<String?> Function() action) async {
    if (busy) {
      return;
    }
    setState(() => busy = true);
    String? message;
    bool success = false;
    try {
      message = await action();
      success = true;
    } on FormatException {
      message = 'Utilise un fichier JSON de 16 Mo maximum exporté depuis Révise tes maths !';
    } catch (_) {
      message = 'Vérifie le fichier et les autorisations de ton appareil, puis réessaie.';
    }
    if (!mounted) {
      return;
    }
    setState(() => busy = false);
    if (message != null) {
      await showMessageDialog(
        context: context,
        title: Text(success ? 'Mes données' : 'Opération impossible'),
        body: Text(message),
      );
    }
  }

  Future<String?> exportFile() async {
    final AppDatabase database = ref.read(appDatabaseProvider);
    final SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
    final AppBackup backup = await AppBackup.create(database, preferences, deckId: widget.deckId);
    if (!mounted) {
      return null;
    }
    final String date = DateTime.now().toIso8601String().substring(0, 10);
    final Uri? saved = await FilePicker.saveFile(
      fileName: 'revise-tes-maths-${backup.isFull ? 'sauvegarde' : 'serie'}-$date.json',
      mimeType: 'application/json',
      bytes: backup.encode(),
    );
    return saved == null
        ? null
        : backup.isFull
        ? 'Sauvegarde enregistrée.'
        : 'Série enregistrée sans tes scores ni tes réglages.';
  }

  Future<String?> importFile() async {
    final List<PlatformFile> files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (files.isEmpty || !mounted) {
      return null;
    }
    final BytesBuilder bytes = BytesBuilder(copy: false);
    await for (final Uint8List chunk in files.single.readAsByteStream()) {
      if (bytes.length + chunk.length > AppBackup.maxBytes) {
        throw const FormatException('Fichier trop volumineux.');
      }
      bytes.add(chunk);
    }
    final AppBackup backup = AppBackup.decode(bytes.takeBytes());
    if (!mounted) {
      return null;
    }
    final String series = switch (backup.decks.length) {
      0 => 'Cette sauvegarde ne contient aucune série. Tes séries actuelles seront supprimées.',
      1 => 'La série de cette sauvegarde remplacera toutes tes séries actuelles.',
      int count => 'Les $count séries de cette sauvegarde remplaceront toutes tes séries actuelles.',
    };
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: Text(backup.isFull ? 'Restaurer la sauvegarde ?' : 'Ajouter une série ?'),
      body: Text(
        backup.isFull
            ? '$series Tes scores, tes dates de révision et tes réglages seront remplacés. Ta classe téléchargée et l’activation des notifications ne changent pas.'
            : 'La série « ${backup.decks.single.name} » sera ajoutée à tes questions personnalisées. Tes autres séries seront conservées.',
      ),
      confirmLabel: backup.isFull ? 'Remplacer' : 'Ajouter',
      destructive: backup.isFull,
    );
    if (!confirmed || !mounted) {
      return null;
    }
    final AppDatabase database = ref.read(appDatabaseProvider);
    final SharedPreferencesWithCache preferences = await ref.read(sharedPreferencesProvider.future);
    await backup.restore(database, preferences);
    if (backup.isFull && mounted) {
      ref.invalidate(sharedPreferencesProvider);
    }
    return backup.isFull ? 'Sauvegarde restaurée.' : 'Série ajoutée à tes questions personnalisées.';
  }
}
