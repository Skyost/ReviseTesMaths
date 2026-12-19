import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/model/error_reporting.dart';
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
import 'package:revise_tes_maths/utils/appearance.dart';
import 'package:revise_tes_maths/utils/font_licenses.dart';

/// Main method.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  runApp(
    const ProviderScope(
      child: _ReviseTesMathsApp(),
    ),
  );
}

/// The main app class.
class _ReviseTesMathsApp extends ConsumerWidget {
  const _ReviseTesMathsApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(errorReportingSettingsProvider);
    // Reschedules the reminders whenever a memorization chip or a setting changes.
    ref.listen(revisionRemindersSchedulerProvider, (_, _) {});
    final FThemeData theme = ref.watch(appearanceProvider(MediaQuery.platformBrightnessOf(context)));
    return MaterialApp(
      title: 'Révise tes maths !',
      localizationsDelegates: FLocalizations.localizationsDelegates,
      // The whole app is in French, including the labels read by screen readers.
      supportedLocales: const [Locale('fr')],
      theme: theme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: theme,
        child: ColoredBox(
          color: theme.colors.background,
          child: child,
        ),
      ),
      routes: {
        IntroPage.routeName: (context) => const IntroPage(),
        GradePickerPage.routeName: (context) => const GradePickerPage(),
        HomePage.routeName: (context) => const HomePage(),
        QuestionCategoryPickerPage.routeName: _pageFromArguments,
        QuestionsPage.routeName: _pageFromArguments,
        CustomDecksPage.routeName: (context) => const CustomDecksPage(),
        CustomDeckPage.routeName: _pageFromArguments,
        CustomQuestionEditorPage.routeName: _pageFromArguments,
        SettingsPage.routeName: (context) => const SettingsPage(),
        AboutPage.routeName: (context) => const AboutPage(),
      },
      initialRoute: HomePage.routeName,
    );
  }
}

/// Builds a page opened with its own instance as route arguments, by its static `push` method.
Widget _pageFromArguments(BuildContext context) => ModalRoute.settingsOf(context)!.arguments as Widget;
