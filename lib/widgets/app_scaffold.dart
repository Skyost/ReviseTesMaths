import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/platform.dart';
import 'package:window_manager/window_manager.dart';

/// Scaffold for the app.
class AppScaffold extends StatelessWidget {
  /// The header of the scaffold.
  final Widget? header;

  /// The children of the scaffold.
  final List<Widget> children;

  /// Whether to center the list.
  final bool center;

  /// Builds a list of widgets.
  final Widget Function(List<Widget> children)? scrollableWidgetBuilder;

  /// Creates a new app scaffold instance.
  const AppScaffold({
    super.key,
    this.header,
    required this.children,
    this.center = true,
    this.scrollableWidgetBuilder,
  });

  @override
  Widget build(BuildContext context) {
    Widget child =
        scrollableWidgetBuilder?.call(children) ??
        ListView(
          shrinkWrap: true,
          padding: kListPadding,
          children: children,
        );
    return FScaffold(
      childPad: false,
      header: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (currentPlatform.isDesktop)
            Padding(
              padding: const EdgeInsets.all(kSeparatorSize),
              child: _DragArea(),
            ),
          if (header != null) header!,
        ],
      ),
      child: center
          ? Center(
              child: child,
            )
          : child,
    );
  }
}

/// Drag area for the app.
class _DragArea extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _DragAreaState();
}

/// The drag area widget state.
class _DragAreaState extends State<_DragArea> with WindowListener {
  /// Whether the drag area is loading.
  bool isLoading = false;

  /// Whether the window is maximized.
  bool? isMaximized;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool isMaximized = await windowManager.isMaximized();
      if (mounted) {
        setState(() => this.isMaximized = isMaximized);
      }
    });
    windowManager.addListener(this);
  }

  @override
  Widget build(BuildContext context) => DragToMoveArea(
    child: SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: kSeparatorSize / 2,
        runSpacing: kSeparatorSize / 2,
        children: [
          FButton.icon(
            style: FButtonStyle.secondary,
            onPress: windowManager.minimize,
            child: Transform.translate(
              offset: const Offset(0, 5),
              child: Icon(
                FIcons.minus,
                size: context.theme.typography.sm.fontSize,
              ),
            ),
          ),
          if (isMaximized == true)
            FButton.icon(
              style: FButtonStyle.secondary,
              onPress: () => doFuture(windowManager.unmaximize),
              child: Transform.flip(
                flipX: true,
                child: Icon(
                  FIcons.copy,
                  size: context.theme.typography.sm.fontSize,
                ),
              ),
            )
          else
            FButton.icon(
              style: FButtonStyle.secondary,
              onPress: isMaximized == null ? null : () => doFuture(windowManager.maximize),
              child: Icon(
                FIcons.square,
                size: context.theme.typography.sm.fontSize,
              ),
            ),
          FButton.icon(
            style: FButtonStyle.destructive,
            onPress: () => doFuture(windowManager.close),
            child: Icon(
              FIcons.x,
              size: context.theme.typography.sm.fontSize,
            ),
          ),
        ],
      ),
    ),
  );

  /// Executes the given future and sets the loading state accordingly.
  void doFuture<T>(Future<T> Function() future) async {
    setState(() => isLoading = true);
    await future();
    if (mounted) {
      setState(() => isLoading = true);
    }
  }

  @override
  void onWindowMaximize() {
    super.onWindowMaximize();
    if (mounted) {
      setState(() => isMaximized = true);
    }
  }

  @override
  void onWindowUnmaximize() {
    super.onWindowUnmaximize();
    if (mounted) {
      setState(() => isMaximized = false);
    }
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }
}
