import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/widgets/hint_text.dart';

/// A titled group of controls that are not tiles, styled like the label of a tile group.
class TitledSection extends StatelessWidget {
  /// The title.
  final String title;

  /// The instructions, if any.
  final String? hint;

  /// The controls.
  final Widget child;

  /// Creates a new titled section instance.
  const TitledSection({
    super.key,
    required this.title,
    this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: kLabelSpacing,
    children: [
      Text(
        title,
        style: context.theme.tileGroupStyle.labelTextStyle.base,
      ),
      if (hint != null) HintText(hint!),
      child,
    ],
  );
}
