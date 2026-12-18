import 'package:flutter/gestures.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/sheet_title.dart';

/// Settings and corrections share the same navigation and scrolling behavior.
Future<T?> showSeriesPanel<T>(
  BuildContext context, {
  double? sheetHeight,
  required Widget Function(ScrollController) builder,
}) {
  return showFSheet<T>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: sheetHeight == null ? 0.5 : (sheetHeight / MediaQuery.sizeOf(context).height).clamp(0.25, 1.0),
      builder: (context, controller) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
        ),
        child: ColoredBox(color: context.theme.colors.background, child: builder(controller)),
      ),
    ),
  );
}

class SeriesPanel extends StatelessWidget {
  final String title;
  final ScrollController? controller;
  final List<Widget> children;
  final Widget? action;
  final double spacing;

  const SeriesPanel({
    super.key,
    required this.title,
    this.controller,
    this.action,
    this.spacing = kSeparatorSize * 2,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final content = [SheetTitle(title), ...children, ?action];
    return ListView(
      controller: controller,
      padding: kListPadding,
      shrinkWrap: true,
      children: spacing == 0
          ? content
          : [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing,
                children: content,
              ),
            ],
    );
  }
}
