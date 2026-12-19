import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/custom_questions/custom_questions.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';
import 'package:revise_tes_maths_questions/question.dart';

/// The answer of a question being written, for one question type.
/// Notifies its listeners whenever a field changes.
abstract class AnswerDraft extends ChangeNotifier {
  /// The maximum number of rows, choices or associations.
  static const int kMaxRows = CustomQuestion.kMaxRows;

  /// The text controllers to dispose.
  final List<TextEditingController> _controllers = [];

  /// Explains what is missing to save the question, if anything.
  String? validate();

  /// Builds the question, even if it is incomplete.
  ChapterQuestion toQuestion({
    required String chapterId,
    required String text,
    String? explanation,
  });

  /// Builds the fields of this answer.
  Widget buildFields();

  /// Creates a text controller that notifies the listeners of this draft.
  @protected
  TextEditingController textController([String? text]) {
    final TextEditingController controller = TextEditingController(text: text)..addListener(notifyListeners);
    _controllers.add(controller);
    return controller;
  }

  /// Disposes a text controller created by [textController].
  @protected
  void disposeTextController(TextEditingController controller) {
    _controllers.remove(controller);
    controller.dispose();
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

/// The title and the instructions of a list of rows.
class RowsHeader extends StatelessWidget {
  /// The title.
  final String title;

  /// The instructions.
  final String hint;

  /// Creates a new rows header instance.
  const RowsHeader({
    super.key,
    required this.title,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: kSeparatorSize),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: kSeparatorSize,
      children: [
        Text(
          title,
          style: context.theme.typography.body.md.copyWith(fontWeight: FontWeight.w600, color: context.theme.colors.foreground),
        ),
        HintText(hint),
      ],
    ),
  );
}

/// A button that removes a row.
class RemoveRowButton extends StatelessWidget {
  /// The accessibility label.
  final String semanticsLabel;

  /// Triggered when pressed, `null` to disable.
  final VoidCallback? onPress;

  /// Creates a new remove row button instance.
  const RemoveRowButton({
    super.key,
    required this.semanticsLabel,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) => FButton.icon(
    variant: .ghost,
    semanticsLabel: semanticsLabel,
    onPress: onPress,
    child: const Icon(FLucideIcons.x),
  );
}

/// A button that adds a row.
class AddRowButton extends StatelessWidget {
  /// The button label.
  final String label;

  /// Triggered when pressed.
  final VoidCallback onPress;

  /// Creates a new add row button instance.
  const AddRowButton({
    super.key,
    required this.label,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: IntrinsicWidth(
      child: FButton(
        variant: .ghost,
        prefix: const Icon(FLucideIcons.plus),
        onPress: onPress,
        child: Text(label),
      ),
    ),
  );
}
