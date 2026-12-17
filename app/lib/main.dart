import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revise_tes_maths/model/legacy_storage.dart';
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
      overrides: [legacyStorageProvider.overrideWithValue(const LegacyStorage(getApplicationSupportDirectory))],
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
