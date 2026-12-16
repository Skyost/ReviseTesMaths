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
