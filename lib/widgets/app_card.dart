import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';

/// A content card with an optional illustration above its title.
class AppCard extends StatelessWidget {
  final Widget? image;
  final Widget title;
  final Widget subtitle;
  final Widget child;

  const AppCard({
    super.key,
    this.image,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => FCard(
    builder: (context, style, _) => Padding(
      padding: style.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image != null) ...[
            ClipRRect(
              borderRadius: context.theme.style.borderRadius.md,
              child: image,
            ),
            const SizedBox(height: kSeparatorSize),
          ],
          DefaultTextStyle.merge(style: style.titleTextStyle, child: title),
          DefaultTextStyle.merge(style: style.subtitleTextStyle, child: subtitle),
          if (image == null) const SizedBox(height: kSeparatorSize),
          child,
        ],
      ),
    ),
  );
}
