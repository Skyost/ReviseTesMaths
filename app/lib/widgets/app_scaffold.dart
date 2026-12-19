import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' hide ErrorWidget;
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/utils/desktop_window.dart';
import 'package:revise_tes_maths/utils/platform.dart';
import 'package:revise_tes_maths/widgets/error.dart';
import 'package:window_manager/window_manager.dart';

/// Builds a list of widgets from an async value.
List<Widget> buildAppScaffoldChildrenFromAsyncValue<T>({
  required BuildContext context,
  required AsyncValue<T> value,
  required List<Widget> Function(BuildContext, T) builder,
  VoidCallback? onRetryPressed,
}) => switch (value) {
  AsyncData() => builder(context, value.value),
  AsyncLoading() => [
    const FCircularProgress(),
  ],
  AsyncError(:final error, :final stackTrace) => [
    ErrorWidget(
      error: error,
      stackTrace: stackTrace,
      onRetryPressed: onRetryPressed,
    ),
  ],
};

/// Allows to build a scaffold with a refresh indicator.
Widget Function(List<Widget> children) scrollableWidgetWithRefreshIndicator({
  required AsyncCallback onRefresh,
}) =>
    (children) => CustomRefreshIndicator(
      onRefresh: onRefresh,
      builder: (context, child, controller) {
        const double iconSize = 30;
        return Stack(
          alignment: Alignment.center,
          children: [
            if (!controller.isIdle)
              Positioned(
                top: 35 * controller.value,
                left: kListPadding.left,
                right: kListPadding.right,
                child: controller.isLoading
                    ? const FCircularProgress(
                        style: .delta(iconStyle: .delta(size: iconSize)),
                      )
                    : const Icon(
                        FLucideIcons.loaderCircle,
                        size: iconSize,
                      ),
              ),
            Transform.translate(
              offset: Offset(0, 3 * iconSize * controller.value),
              child: child,
            ),
          ],
        );
      },
      child: ScrollConfiguration(
        behavior: _ScrollBehavior(),
        child: ListView(
          padding: kListPadding,
          children: children,
        ),
      ),
    );

/// Standard header for pages with a single back action.
/// The page may refuse to be left with a [PopScope]. The button is disabled if [enabled] is `false`.
FHeader backHeader(BuildContext context, String title, {List<Widget> suffixes = const [], bool enabled = true}) => FHeader.nested(
  title: Text(title, maxLines: 2),
  prefixes: [
    FHeaderAction.back(onPress: enabled ? () => Navigator.maybePop(context) : null),
  ],
  suffixes: suffixes,
);

/// Scaffold for the app.
class AppScaffold extends ConsumerWidget {
  /// The header of the scaffold.
  final Widget? header;

  /// The children of the scaffold.
  final List<Widget> children;

  /// Whether to center the list.
  final bool center;

  /// Builds a list of widgets.
  final Widget Function(List<Widget> children)? scrollableWidgetBuilder;

  /// The space between two children.
  final double spacing;

  /// Creates a new app scaffold instance.
  const AppScaffold({
    super.key,
    this.header,
    required this.children,
    this.center = true,
    this.scrollableWidgetBuilder,
    this.spacing = kSeparatorSize * 2,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Window? window = currentPlatform.isDesktop ? ref.watch(desktopWindowProvider).value : null;
    final List<Widget> spaced = [
      for (int i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: spacing),
        children[i],
      ],
    ];
    final Widget child =
        scrollableWidgetBuilder?.call(spaced) ??
        ListView(
          shrinkWrap: true,
          padding: kListPadding,
          children: spaced,
        );
    return FScaffold(
      childPad: false,
      header: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (window != null)
            Padding(
              padding: const EdgeInsets.all(kSeparatorSize),
              child: _DragArea(window),
            ),
          ?header,
        ],
      ),
      child: center ? Center(child: child) : child,
    );
  }
}

/// Drag area for the app.
class _DragArea extends StatefulWidget {
  final Window window;

  const _DragArea(this.window);

  @override
  State<StatefulWidget> createState() => _DragAreaState();
}

/// The drag area widget state.
class _DragAreaState extends State<_DragArea> {
  late final ListenerId listener;
  late bool isMaximized;

  @override
  void initState() {
    super.initState();
    isMaximized = widget.window.isMaximized;
    listener = widget.window.addListener((event) {
      if (mounted && (event is WindowMaximizedEvent || event is WindowRestoredEvent)) {
        setState(() => isMaximized = widget.window.isMaximized);
      }
    });
  }

  @override
  Widget build(BuildContext context) => DragToMoveArea(
    window: widget.window,
    child: SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: kSeparatorSize / 2,
        runSpacing: kSeparatorSize / 2,
        children: [
          FButton.icon(
            variant: .secondary,
            onPress: widget.window.minimize,
            child: Transform.translate(
              offset: const Offset(0, 5),
              child: Icon(
                FLucideIcons.minus,
                size: context.theme.typography.body.sm.fontSize,
              ),
            ),
          ),
          if (isMaximized)
            FButton.icon(
              variant: .secondary,
              onPress: widget.window.unmaximize,
              child: Transform.flip(
                flipX: true,
                child: Icon(
                  FLucideIcons.copy,
                  size: context.theme.typography.body.sm.fontSize,
                ),
              ),
            )
          else
            FButton.icon(
              variant: .secondary,
              onPress: widget.window.maximize,
              child: Icon(
                FLucideIcons.square,
                size: context.theme.typography.body.sm.fontSize,
              ),
            ),
          FButton.icon(
            variant: .destructive,
            onPress: widget.window.close,
            child: Icon(
              FLucideIcons.x,
              size: context.theme.typography.body.sm.fontSize,
            ),
          ),
        ],
      ),
    ),
  );

  @override
  void dispose() {
    widget.window.removeListener(listener);
    super.dispose();
  }
}

/// Allows to display a refresh indicator on desktop platforms as well.
class _ScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => kDebugMode
      ? {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
        }
      : super.dragDevices;
}
