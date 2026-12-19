import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';

/// Shows a dialog with a scrollable message and a row of actions.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required Widget title,
  required Widget body,
  required List<Widget> actions,
}) => showFDialog<T>(
  context: context,
  useSafeArea: true,
  builder: (context, _, animation) => FDialog(
    animation: animation,
    builder: (context, style) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kSeparatorSize,
        children: [
          DefaultTextStyle.merge(style: style.titleTextStyle, child: title),
          Flexible(
            child: SingleChildScrollView(
              child: DefaultTextStyle.merge(style: style.bodyTextStyle, child: body),
            ),
          ),
          Row(
            spacing: kSeparatorSize,
            children: [
              for (final action in actions) Expanded(child: action),
            ],
          ),
        ],
      ),
    ),
  ),
);

/// Shows a message with a single button to close it.
Future<void> showMessageDialog({
  required BuildContext context,
  required Widget title,
  required Widget body,
}) => showAppDialog<void>(
  context: context,
  title: title,
  body: body,
  actions: [
    Builder(
      builder: (context) => FButton(
        onPress: () => Navigator.pop(context),
        child: const Text('Fermer'),
      ),
    ),
  ],
);

/// Asks the user to confirm an action. Returns `true` only if confirmed.
Future<bool> showConfirmationDialog({
  required BuildContext context,
  required Widget title,
  required Widget body,
  required String confirmLabel,
  bool destructive = false,
}) async =>
    await showAppDialog<bool>(
      context: context,
      title: title,
      body: body,
      actions: [
        FButton(
          variant: .outline,
          onPress: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FButton(
          variant: destructive ? .destructive : .primary,
          onPress: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ) ==
    true;

/// Asks the user to type a short text. Returns `null` if cancelled.
Future<String?> showTextInputDialog({
  required BuildContext context,
  required Widget title,
  required String label,
  String initialValue = '',
  required String confirmLabel,
  int? maxLength,
}) async {
  final TextEditingController controller = TextEditingController(text: initialValue);
  bool isFilled() => controller.text.trim().isNotEmpty;
  void submit(BuildContext context) {
    if (isFilled()) {
      Navigator.pop(context, controller.text.trim());
    }
  }

  try {
    final String? result = await showAppDialog<String>(
      context: context,
      title: title,
      body: Builder(
        builder: (context) => FTextField(
          control: .managed(controller: controller),
          label: Text(label),
          autofocus: true,
          maxLength: maxLength,
          textInputAction: TextInputAction.done,
          onSubmit: (_) => submit(context),
        ),
      ),
      actions: [
        Builder(
          builder: (context) => FButton(
            variant: .outline,
            onPress: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => FButton(
            onPress: isFilled() ? () => submit(context) : null,
            child: Text(confirmLabel),
          ),
        ),
      ],
    );
    return result;
  } finally {
    // Let the closing animation finish before releasing the controller.
    Future.delayed(const Duration(seconds: 1), controller.dispose);
  }
}
