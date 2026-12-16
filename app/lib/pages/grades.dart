import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/widgets/app_card.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/grade.dart';

/// The grade picker page.
class GradePickerPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/grades';

  /// Creates a new grade page.
  const GradePickerPage({
    super.key,
  });

  @override
  ConsumerState<GradePickerPage> createState() => _GradePickerPageState();
}

/// Keeps the picker open until the selected grade is available offline.
class _GradePickerPageState extends ConsumerState<GradePickerPage> {
  /// The grade currently being downloaded, if any.
  Grade? downloading;

  /// The grade for which the last download failed.
  Grade? failed;

  @override
  Widget build(BuildContext context) {
    AsyncValue<List<Grade>> grades = ref.watch(gradeListProvider);
    return PopScope(
      canPop: downloading == null,
      child: AppScaffold(
        header: FHeader.nested(
          prefixes: [
            FHeaderAction.back(
              onPress: downloading == null ? () => Navigator.pop(context) : null,
            ),
          ],
          title: const Text('Choisis ta classe'),
        ),
        scrollableWidgetBuilder: scrollableWidgetWithRefreshIndicator(
          onRefresh: () async {
            if (downloading == null) {
              await ref.read(gradeListProvider.notifier).refreshGrades();
            }
          },
        ),
        children: buildAppScaffoldChildrenFromAsyncValue(
          context: context,
          value: grades,
          builder: createBodyWidgets,
          onRetryPressed: ref.read(gradeListProvider.notifier).refreshGrades,
        ),
      ),
    );
  }

  /// Creates the body widgets.
  List<Widget> createBodyWidgets(BuildContext context, List<Grade> grades) => [
    for (Grade grade in grades)
      AppCard(
        image: GradeWidget(
          grade: grade,
        ),
        title: Text(grade.name),
        subtitle: failed == grade ? Text('Impossible de télécharger les questions. Vérifie ta connexion.', style: TextStyle(color: context.theme.colors.error)) : Text('${grade.chapterCount} chapitres'),
        child: Padding(
          padding: const EdgeInsets.only(top: kSeparatorSize),
          child: FButton(
            prefix: downloading == grade ? const FCircularProgress() : const Icon(FLucideIcons.check),
            onPress: downloading == null ? () => selectGrade(grade) : null,
            child: Flexible(
              child: Text(
                downloading == grade
                    ? 'Téléchargement…'
                    : failed == grade
                    ? 'Réessayer'
                    : 'Choisir',
              ),
            ),
          ),
        ),
      ),
  ];

  /// Only report a successful selection once all chapters and questions are saved.
  Future<void> selectGrade(Grade grade) async {
    setState(() {
      downloading = grade;
      failed = null;
    });
    bool success = await ref.read(currentGradeProvider.notifier).changeGrade(grade);
    if (!mounted) {
      return;
    }
    if (success) {
      Navigator.pop(context, grade);
    } else {
      setState(() {
        downloading = null;
        failed = grade;
      });
    }
  }
}
