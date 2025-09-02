import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:url_launcher/url_launcher.dart';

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
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: FAlert(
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
                label: Text(expanded ? 'Masquer la trace' : 'Afficher la trace'),
                value: expanded,
                onChange: toggleStackTrace,
                style: (style) => style.copyWith(
                  childPadding: EdgeInsets.only(right: style.childPadding.horizontal / 2),
                  trackColor: FWidgetStateMap<Color>({
                    WidgetState.selected: context.theme.colors.error,
                    WidgetState.any: context.theme.colors.error.withValues(alpha: 0.25),
                  }),
                  labelTextStyle: FWidgetStateMap<TextStyle>.all(style.errorTextStyle),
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
                  style: TextStyle(fontSize: context.theme.typography.xs.fontSize),
                ),
              ),
            ],
          ),
          style: FAlertStyle.destructive(),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: kSeparatorSize),
        child: FutureBuilder(
          future: canLaunchUrl(reportIssueUrl),
          builder: (context, asyncSnapshot) => FButton(
            onPress: asyncSnapshot.data == true ? () => launchUrl(reportIssueUrl) : null,
            style: FButtonStyle.outline(),
            prefix: const Icon(FIcons.bug),
            child: const Text('Signaler'),
          ),
        ),
      ),
      if (widget.onRetryPressed != null)
        FButton(
          onPress: widget.onRetryPressed,
          prefix: const Icon(FIcons.refreshCcw),
          child: const Text('Réessayer'),
        ),
    ],
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// The issues URL.
  Uri get reportIssueUrl => Uri.parse('$kGithubUrl/issues?labels=bug&title=${Uri.encodeComponent('`${widget.error}`')}&body=${Uri.encodeComponent(widget.stackTrace.toString())}');

  /// Toggles the stacktrace.
  void toggleStackTrace([bool? value]) {
    setState(() => expanded = value ?? !expanded);
    controller.toggle();
  }
}
