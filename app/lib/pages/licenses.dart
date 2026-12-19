import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';

/// One notice may cover several packages and a package may have several notices.
/// Defer parsing the paragraphs until the student opens a package.
final licensesProvider = FutureProvider.autoDispose((ref) async {
  final packages = <String, List<LicenseEntry>>{};
  await for (final entry in LicenseRegistry.licenses) {
    for (final name in entry.packages) {
      (packages[name] ??= []).add(entry);
    }
  }
  return packages.entries.toList()..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
});

/// The application license and the notices of the bundled libraries and fonts.
class LicensesPage extends ConsumerStatefulWidget {
  final String? version;

  const LicensesPage({super.key, this.version});

  @override
  ConsumerState<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends ConsumerState<LicensesPage> {
  String query = '';

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: backHeader(context, 'Licences'),
    center: false,
    children: [
      FTile(
        prefix: const Icon(FLucideIcons.scale),
        title: const Text('Révise tes maths !', maxLines: 2),
        subtitle: const Text('Application libre sous licence GNU GPL v3.', maxLines: 3),
        details: widget.version == null ? null : Text(widget.version!),
      ),
      FTextField(
        hint: 'Bibliothèque ou police',
        prefixBuilder: (_, _, _) => const Padding(
          padding: EdgeInsetsDirectional.only(start: kSeparatorSize),
          child: Icon(FLucideIcons.search),
        ),
        clearable: (value) => value.text.isNotEmpty,
        control: .managed(onChange: (value) => setState(() => query = value.text.trim().toLowerCase())),
      ),
      ...buildAppScaffoldChildrenFromAsyncValue(
        context: context,
        value: ref.watch(licensesProvider),
        onRetryPressed: () => ref.invalidate(licensesProvider),
        builder: (context, packages) {
          final groups = <String, List<NavigationTile>>{};
          for (final MapEntry(key: name, value: licenses) in packages) {
            if (name.isEmpty || !name.toLowerCase().contains(query)) {
              continue;
            }
            final initial = name.startsWith('_') ? '#' : name.characters.first.toUpperCase();
            (groups[initial] ??= []).add(
              NavigationTile(
                prefix: const Icon(FLucideIcons.fileText),
                title: Text(name, maxLines: 3),
                onPress: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => _LicensePage(name: name, licenses: licenses),
                  ),
                ),
              ),
            );
          }
          return [
            if (groups.isEmpty) const HintText('Aucun résultat', textAlign: TextAlign.center),
            for (final group in groups.entries) FTileGroup(label: groups.length > 1 ? Text(group.key) : null, children: group.value),
          ];
        },
      ),
    ],
  );
}

/// Preserves the original notice text, indentation and centered headings.
class _LicensePage extends StatelessWidget {
  final String name;
  final List<LicenseEntry> licenses;

  const _LicensePage({required this.name, required this.licenses});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: backHeader(context, name),
    center: false,
    children: [
      for (final (index, license) in licenses.indexed) ...[
        if (index > 0) const FDivider(),
        SelectionArea(
          child: Column(
            spacing: kSeparatorSize,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final paragraph in license.paragraphs)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: paragraph.indent > 0 ? paragraph.indent * kSeparatorSize : 0),
                  child: Text(
                    paragraph.text,
                    textAlign: paragraph.indent == LicenseParagraph.centeredIndent ? TextAlign.center : TextAlign.start,
                    style: context.theme.typography.body.sm.copyWith(height: 1.5),
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );
}
