import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/chapter.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/pool.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/settings.dart';
import 'package:revise_tes_maths/pages/questions/series.dart';
import 'package:revise_tes_maths/utils/async_read.dart';
import 'package:revise_tes_maths/widgets/app_scaffold.dart';
import 'package:revise_tes_maths/widgets/chapter_list.dart';
import 'package:revise_tes_maths/widgets/tiles.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The question category picker widget.
class QuestionCategoryPickerPage extends ConsumerStatefulWidget {
  /// The route name.
  static const String routeName = '/categories';

  /// The selected chapter.
  final String chapterId;

  /// Creates a new question category picker instance.
  const QuestionCategoryPickerPage({
    super.key,
    required this.chapterId,
  });

  /// Opens the categories of the chapter [chapterId].
  static Future<void> push(BuildContext context, String chapterId) => Navigator.pushNamed(context, routeName, arguments: QuestionCategoryPickerPage(chapterId: chapterId));

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _QuestionCategoryPickerPageState();
}

/// The question category picker page state.
class _QuestionCategoryPickerPageState extends ConsumerState<QuestionCategoryPickerPage> with SeriesLoader<QuestionCategoryPickerPage> {
  @override
  Widget build(BuildContext context) {
    final Chapter? chapter = ref.watch(chapterListProvider).value?.where((chapter) => chapter.id == widget.chapterId).firstOrNull;
    return AppScaffold(
      center: false,
      header: FHeader.nested(
        prefixes: [FHeaderAction.back(onPress: () => Navigator.pop(context))],
        title: const Text('Questions'),
      ),
      children: [
        if (chapter != null)
          Row(
            spacing: kSeparatorSize,
            children: [
              AccentIcon(child: ChapterIcon(chapter.iconCodePoint)),
              Expanded(
                child: Text(chapter.name, style: context.theme.typography.body.lg.copyWith(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        const Text(
          'Quel type de questions souhaites-tu faire ?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        FTileGroup(
          children: [
            for (final item in _Category.values)
              NavigationTile(
                prefix: Icon(item.icon),
                title: Text(item.title),
                subtitle: Text(item.description, maxLines: 10),
                onPress: isLoading ? null : () => onPicked(item),
              ),
          ],
        ),
      ],
    );
  }

  /// Asks for the series settings, then starts a series from the picked category.
  Future<void> onPicked(_Category item) => loadSeries(() async {
    final QuestionPoolParams pool = (chapterId: widget.chapterId, category: item.category);
    final int max = await ref.readOnce(questionCountProvider(pool).future);
    if (!mounted) {
      return;
    }
    await startSeries(
      context,
      maxQuestionCount: max,
      settings: QuestionListSettings.drawnFrom(max),
      generate: (settings) async => (await ref.readOnce(questionPoolProvider(pool).future)).prepare(count: settings.count),
    );
  });
}

enum _Category {
  quick(QuestionCategory.quick, FLucideIcons.clock, 'Questions rapides', 'Faire une série de questions rapides, destinées à la mémorisation et à la compréhension des bases du chapitre.'),
  normal(QuestionCategory.normal, FLucideIcons.messageCircleQuestionMark, 'Questions normales', 'Faire des questions classiques mais plus longues, pour une compréhension approfondie des notions.'),
  mixed(null, FLucideIcons.blend, 'Mixte', 'Alterner questions rapides et questions normales, à parts égales si possible.');

  final QuestionCategory? category;
  final IconData icon;
  final String title;
  final String description;

  const _Category(this.category, this.icon, this.title, this.description);
}
