import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' hide ErrorWidget;
import 'package:revise_tes_maths/utils/app_theme.dart';
import 'package:revise_tes_maths/widgets/error.dart';
import 'package:revise_tes_maths/widgets/link_button.dart';

void main() {
  testWidgets('An error can be reported in a prefilled issue, with a short stack trace', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: appThemes.light,
          child: SingleChildScrollView(
            child: ErrorWidget(
              error: 'Erreur & détails',
              stackTrace: StackTrace.fromString(List.generate(100, (i) => '#$i main').join('\n')),
            ),
          ),
        ),
      ),
    );
    final Uri url = tester.widget<LinkButton>(find.byType(LinkButton)).url;
    expect(url.path, '/Skyost/ReviseTesMaths/issues/new');
    expect(url.queryParameters['title'], '`Erreur & détails`');
    expect(url.queryParameters['body']!.split('\n'), hasLength(30));
  });
}
