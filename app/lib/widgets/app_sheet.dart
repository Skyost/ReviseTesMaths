import 'package:flutter/gestures.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/sheet_title.dart';

/// Opens a scrollable bottom sheet with a shared drag and dismissal behavior.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  double? sheetHeight,
  bool fitContent = false,
  required Widget Function(ScrollController?) builder,
}) {
  Widget content(BuildContext context, ScrollController? controller) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
    ),
    child: ColoredBox(color: context.theme.colors.background, child: builder(controller)),
  );

  return showFSheet<T>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    useSafeArea: true,
    builder: (context) => fitContent
        ? content(context, null)
        : DraggableScrollableSheet(
            initialChildSize: sheetHeight == null ? 0.5 : ((sheetHeight + MediaQuery.viewPaddingOf(context).bottom) / MediaQuery.sizeOf(context).height).clamp(0.25, 1.0),
            builder: content,
          ),
  );
}

/// A titled, scrollable sheet with an optional action after its content.
class AppSheet extends StatelessWidget {
  /// The heading above the sheet content.
  final String title;

  /// The scroll controller supplied by the enclosing sheet, if any.
  final ScrollController? controller;

  /// The sections displayed between the title and the action.
  final List<Widget> children;

  /// An optional final control, such as a confirmation button.
  final Widget? action;

  /// The vertical gap between successive sections.
  final double spacing;

  /// Creates a sheet whose title and action scroll with its content.
  const AppSheet({
    super.key,
    required this.title,
    this.controller,
    this.action,
    this.spacing = kSeparatorSize * 2,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> content = [SheetTitle(title), ...children, ?action];
    return ListView(
      controller: controller,
      // Forui leaves the bottom inset to the content of bottom sheets.
      padding: kListPadding.copyWith(
        top: kSeparatorSize * 2,
        bottom: kListPadding.bottom + MediaQuery.paddingOf(context).bottom,
      ),
      shrinkWrap: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: content,
        ),
      ],
    );
  }
}
