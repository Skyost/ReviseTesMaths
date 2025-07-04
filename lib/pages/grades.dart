import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/grade.dart';

/// The grade picker page.
class GradePickerPage extends ConsumerWidget {
  /// The route name.
  static const String routeName = '/grades';

  /// Creates a new grade page.
  const GradePickerPage({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<List<Grade>> grades = ref.watch(gradeListProvider);
    return AppScaffold(
      header: FHeader.nested(
        prefixes: [
          FHeaderAction.back(
            onPress: () => Navigator.pop(context),
          ),
        ],
        title: const Text('Choisis ta classe'),
      ),
      children: switch (grades) {
        AsyncData() => createBodyWidgets(context, grades.value),
        AsyncLoading() => [
          const FProgress.circularIcon(),
        ],
        AsyncError(:final error) => [
          Text(error.toString()), // TODO: Make an error widget
        ],
      },
    );
  }

  /// Creates the body widgets.
  List<Widget> createBodyWidgets(BuildContext context, List<Grade> grades) => [
    for (Grade grade in grades)
      FCard(
        image: GradeWidget(
          grade: grade,
        ),
        title: Text(grade.name),
        subtitle: Text('${grade.chapterCount} chapitres'),
        child: Padding(
          padding: EdgeInsets.only(top: kSeparatorSize),
          child: FButton(
            prefix: Icon(FIcons.check),
            onPress: () => Navigator.pop(context, grade),
            child: Text('Choisir'),
          ),
        ),
      ),
  ];
}
