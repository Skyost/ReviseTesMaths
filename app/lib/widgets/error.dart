import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/link_button.dart';

/// A widget displaying an error.
class ErrorWidget extends StatefulWidget {
  /// The error.
  final Object error;

  /// The stacktrace.
  final StackTrace stackTrace;

  /// The callback to call when the user wants to retry.
  final VoidCallback? onRetryPressed;

  /// Creates an error widget.
  const ErrorWidget({
    super.key,
    required this.error,
    required this.stackTrace,
    this.onRetryPressed,
  });

  @override
  State<StatefulWidget> createState() => _ErrorWidgetState();
}

/// The error widget state.
class _ErrorWidgetState extends State<ErrorWidget> with SingleTickerProviderStateMixin<ErrorWidget> {
  /// The animation controller.
  late final AnimationController controller = AnimationController(
    duration: const Duration(milliseconds: 300),
    vsync: this,
  );

  /// The reveal stacktrace animation.
  late final Animation<double> animation = CurvedAnimation(
    parent: controller,
    curve: Curves.easeInOut,
  );

  /// Whether the stacktrace is expanded.
  bool expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    spacing: kSeparatorSize,
    children: [
      FAlert(
        title: const Text('Erreur'),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: kSeparatorSize),
              child: Text('Une erreur est survenue : "${widget.error}".'),
            ),
            FSwitch(
              label: Text(
                expanded ? 'Masquer la trace' : 'Afficher la trace',
                style: TextStyle(color: context.theme.colors.error),
              ),
              value: expanded,
              onChange: toggleStackTrace,
              style: .delta(
                trackColor: .delta([
                  .base(context.theme.colors.error.withValues(alpha: 0.25)),
                  .exact({.selected}, context.theme.colors.error),
                ]),
              ),
            ),
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) => FCollapsible(
                value: animation.value,
                child: child!,
              ),
              child: Text(
                widget.stackTrace.toString(),
                style: TextStyle(fontSize: context.theme.typography.body.xs.fontSize),
              ),
            ),
          ],
        ),
        variant: .destructive,
      ),
      LinkButton(
        url: reportIssueUrl,
        variant: .outline,
        icon: FLucideIcons.bug,
        child: const Text('Signaler'),
      ),
      if (widget.onRetryPressed != null)
        FButton(
          onPress: widget.onRetryPressed,
          prefix: const Icon(FLucideIcons.refreshCcw),
          child: const Text('Réessayer'),
        ),
    ],
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Opens a prefilled issue. GitHub rejects long URLs, so only the start of the stack trace is sent.
  Uri get reportIssueUrl => Uri.parse('$kGithubUrl/issues/new').replace(
    queryParameters: {
      'labels': 'bug',
      'title': '`${widget.error}`',
      'body': widget.stackTrace.toString().split('\n').take(30).join('\n'),
    },
  );

  /// Toggles the stacktrace.
  void toggleStackTrace([bool? value]) {
    setState(() => expanded = value ?? !expanded);
    controller.toggle();
  }
}
