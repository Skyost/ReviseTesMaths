import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/category.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/context.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/questions/settings.dart';
import 'package:revise_tes_maths/utils/async_read.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';

/// The question category picker widget.
class QuestionCategoryPickerPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/categories';

  /// The chapter id argument.
  static const String chapterIdArgument = 'chapterId';

  /// The selected chapter.
  final String chapterId;

  /// Creates a new question category picker instance.
  const QuestionCategoryPickerPage({
    super.key,
    required this.chapterId,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _QuestionCategoryPickerPageState();
}

/// The question category picker page state.
class _QuestionCategoryPickerPageState extends ConsumerState<QuestionCategoryPickerPage> {
  /// Whether to display a loading indicator.
  bool isLoading = false;

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: FHeader.nested(
      prefixes: [
        FHeaderAction.back(
          onPress: () => Navigator.pop(context),
        ),
      ],
      title: const Text('Questions'),
    ),
    children: [
      const Padding(
        padding: EdgeInsets.only(bottom: kSeparatorSize * 2),
        child: Text(
          'Quel type de questions souhaites-tu faire ?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      FTileGroup(
        children: [
          FTile(
            enabled: !isLoading,
            prefix: const Icon(FLucideIcons.clock),
            title: const Text('Questions rapides'),
            subtitle: const Text(
              'Faire une série de questions rapides, destinées à la mémorisation et à la compréhension des bases du chapitre.',
              maxLines: 3,
            ),
            suffix: const Icon(FLucideIcons.chevronRight),
            onPress: isLoading ? null : () => onPicked(_QuestionCategoryPickerResult.quick),
          ),
          FTile(
            enabled: !isLoading,
            prefix: const Icon(FLucideIcons.messageCircleQuestionMark),
            title: const Text('Questions normales'),
            subtitle: const Text(
              'Faire des questions classiques mais plus longues, pour une compréhension approfondie des notions.',
              maxLines: 3,
            ),
            suffix: const Icon(FLucideIcons.chevronRight),
            onPress: isLoading ? null : () => onPicked(_QuestionCategoryPickerResult.normal),
          ),
          FTile(
            enabled: !isLoading,
            prefix: const Icon(FLucideIcons.blend),
            title: const Text('Mixte'),
            subtitle: const Text(
              'Alterner questions rapides et questions normales, à parts égales si possible.',
              maxLines: 3,
            ),
            suffix: const Icon(FLucideIcons.chevronRight),
            onPress: isLoading ? null : () => onPicked(_QuestionCategoryPickerResult.mixed),
          ),
        ],
      ),
    ],
  );

  /// Triggered when a question category is picked.
  Future<void> onPicked(_QuestionCategoryPickerResult category) async {
    setState(() => isLoading = true);
    int chapterQuestionsCount = await ref.readOnce(
      questionCountProvider(
        (
          chapterId: widget.chapterId,
          category: category.category,
        ),
      ).future,
    );
    if (!mounted) {
      return;
    }
    QuestionListSettings? settings = await QuestionListSettingsSheet.configure<QuestionListSettings>(
      context,
      maxQuestionCount: chapterQuestionsCount,
      settings: QuestionListSettings(count: math.min(chapterQuestionsCount, QuestionListSettings.kDefaultCount)),
    );
    if (!mounted) {
      return;
    }
    if (settings == null) {
      setState(() => isLoading = false);
    } else {
      List<QuestionContext> questions = (await ref.readOnce(
        questionPoolProvider(
          (
            chapterId: widget.chapterId,
            category: category.category,
            count: null,
          ),
        ).future,
      )).prepare(count: settings.count);
      if (!mounted) {
        return;
      }
      setState(() => isLoading = false);
      Navigator.pushNamed(
        context,
        QuestionsPage.routeName,
        arguments: {
          QuestionsPage.questionsArgument: questions,
          QuestionsPage.enableCounterArgument: settings.chronometer,
        },
      );
    }
  }
}

/// Contains the result of the question category picker.
enum _QuestionCategoryPickerResult {
  /// The user picked the quick questions category.
  quick(category: QuestionCategory.quick),

  /// The user picked the normal questions category.
  normal(category: QuestionCategory.normal),

  /// The user picked the mixed questions category.
  mixed;

  /// The associated question category.
  final QuestionCategory? category;

  /// Creates a new question category picker result instance.
  const _QuestionCategoryPickerResult({
    this.category,
  });
}
