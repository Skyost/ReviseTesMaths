import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/pages/about.dart';
import 'package:revise_tes_maths/pages/categories.dart';
import 'package:revise_tes_maths/pages/grades.dart';
import 'package:revise_tes_maths/pages/home.dart';
import 'package:revise_tes_maths/pages/intro.dart';
import 'package:revise_tes_maths/pages/questions/page.dart';
import 'package:revise_tes_maths/pages/settings.dart';
import 'package:revise_tes_maths/utils/brightness_listener.dart';
import 'package:revise_tes_maths/utils/platform.dart';
import 'package:window_manager/window_manager.dart';

/// Main method.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (currentPlatform.isDesktop) {
    await windowManager.ensureInitialized();
    windowManager.waitUntilReadyToShow(
      const WindowOptions(
        titleBarStyle: TitleBarStyle.hidden,
        center: !kDebugMode,
      ),
      () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }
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
  Widget build(BuildContext context) => MaterialApp(
    title: 'Revise tes maths !',
    localizationsDelegates: [
      FLocalizations.delegate,
    ],
    builder: (context, child) => FTheme(
      data: currentBrightness == Brightness.dark ? FThemes.zinc.dark : FThemes.zinc.light,
      child: ColoredBox(
        color: context.theme.colors.background,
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
          chapterId: arguments[QuestionCategoryPickerPage.kChapterIdArgument],
        );
      },
      QuestionsPage.routeName: (context) {
        Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return QuestionsPage(
          questions: arguments[QuestionsPage.kQuestionsArgument],
          enableCounter: arguments[QuestionsPage.kEnableCounterArgument],
        );
      },
      SettingsPage.routeName: (context) => const SettingsPage(),
      AboutPage.routeName: (context) => const AboutPage(),
    },
    initialRoute: HomePage.routeName,
  );
}
