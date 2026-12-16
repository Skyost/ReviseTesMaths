import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/reminders/revision_reminders.dart';
import 'package:revise_tes_maths/pages/about.dart';
import 'package:revise_tes_maths/pages/categories.dart';
import 'package:revise_tes_maths/pages/custom_questions/deck.dart';
import 'package:revise_tes_maths/pages/custom_questions/decks.dart';
import 'package:revise_tes_maths/pages/custom_questions/editor.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/utils/brightness_listener.dart';

/// Main method.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      child: _ReviseTesMathsApp(),
    ),
  );
}

/// The main app class.
class _ReviseTesMathsApp extends ConsumerStatefulWidget {
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ReviseTesMathsAppState();
}

/// The main app widget state.
class _ReviseTesMathsAppState extends ConsumerState<_ReviseTesMathsApp> with BrightnessListener<_ReviseTesMathsApp> {
  @override
  Widget build(BuildContext context) {
    // Reschedules the reminders whenever a memorization chip or a setting changes.
    ref.listen(revisionRemindersSchedulerProvider, (_, _) {});
    final theme = currentBrightness == Brightness.dark ? appThemes.dark : appThemes.light;
    return MaterialApp(
      title: 'Révise tes maths !',
      localizationsDelegates: FLocalizations.localizationsDelegates,
      supportedLocales: FLocalizations.supportedLocales,
      theme: theme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: theme,
        child: ColoredBox(
          color: theme.colors.background,
          child: child!,
        ),
      ),
      routes: {
        IntroPage.routeName: (context) => const IntroPage(),
        GradePickerPage.routeName: (context) => const GradePickerPage(),
        HomePage.routeName: (context) => const HomePage(),
        QuestionCategoryPickerPage.routeName: (context) {
          Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return QuestionCategoryPickerPage(
            chapterId: arguments[QuestionCategoryPickerPage.chapterIdArgument],
          );
        },
        QuestionsPage.routeName: (context) {
          Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return QuestionsPage(
            questions: arguments[QuestionsPage.questionsArgument],
            enableCounter: arguments[QuestionsPage.enableCounterArgument],
            returnRouteName: arguments[QuestionsPage.returnRouteNameArgument] ?? HomePage.routeName,
          );
        },
        CustomDecksPage.routeName: (context) => const CustomDecksPage(),
        CustomDeckPage.routeName: (context) {
          Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return CustomDeckPage(
            deckId: arguments[CustomDeckPage.deckIdArgument],
          );
        },
        CustomQuestionEditorPage.routeName: (context) {
          Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return CustomQuestionEditorPage(
            deckId: arguments[CustomQuestionEditorPage.deckIdArgument],
            question: arguments[CustomQuestionEditorPage.questionArgument],
          );
        },
        SettingsPage.routeName: (context) => const SettingsPage(),
        AboutPage.routeName: (context) => const AboutPage(),
      },
      initialRoute: HomePage.routeName,
    );
  }
}
