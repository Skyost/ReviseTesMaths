import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A button that opens [url], disabled when no application can open it.
class LinkButton extends StatefulWidget {
  /// The URL to open.
  final Uri url;

  /// The leading icon.
  final IconData? icon;

  /// The button variant.
  final FButtonVariant variant;

  /// The size of the button, including its label and leading icon.
  final FButtonSizeVariant size;

  /// The label.
  final Widget child;

  /// Creates a new link button instance.
  const LinkButton({
    super.key,
    required this.url,
    this.icon,
    this.variant = .primary,
    this.size = .md,
    required this.child,
  });

  @override
  State<LinkButton> createState() => _LinkButtonState();
}

/// The link button state.
class _LinkButtonState extends State<LinkButton> {
  /// Whether the URL can be opened, checked once per URL.
  late Future<bool> canLaunch = canLaunchUrl(widget.url);

  @override
  void didUpdateWidget(LinkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      canLaunch = canLaunchUrl(widget.url);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: canLaunch,
    builder: (context, snapshot) => FButton(
      variant: widget.variant,
      size: widget.size,
      prefix: widget.icon == null ? null : Icon(widget.icon),
      onPress: snapshot.data == true ? () => launchUrl(widget.url) : null,
      child: widget.child,
    ),
  );
}
