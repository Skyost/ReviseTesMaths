import 'dart:convert';
import 'dart:typed_data';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/question.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Displays a question's figure in the exercise and in its correction.
class QuestionFigureWidget extends StatelessWidget {
  /// The compiled figure and its description.
  final QuestionFigure figure;

  /// Creates a new question figure widget.
  const QuestionFigureWidget({
    super.key,
    required this.figure,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: FTappable(
      semanticsHint: 'Agrandir la figure',
      onPress: () => _showFigure(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kSeparatorSize),
        child: ColoredBox(
          // The same colours and labels must stay visible in both themes.
          color: Colors.white,
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420, maxHeight: 280),
                child: _buildFigure(),
              ),
              const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(FLucideIcons.zoomIn, size: 16, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Keeps the exercise usable if decoding fails on the device.
  Widget _buildFigure() => VectorGraphic(
    loader: QuestionFigureLoader(figure.data),
    semanticsLabel: figure.description,
    errorBuilder: (context, error, stackTrace) => Padding(
      padding: const EdgeInsets.all(kSeparatorSize * 2),
      child: Text(figure.description, style: const TextStyle(color: Colors.black)),
    ),
  );

  /// Lets the student zoom and pan without changing the current answer.
  Future<void> _showFigure(BuildContext context) => showFDialog<void>(
    context: context,
    useSafeArea: true,
    builder: (context, _, animation) => ColoredBox(
      color: Colors.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 6,
              child: _buildFigure(),
            ),
          ),
          Positioned(
            top: kSeparatorSize,
            right: kSeparatorSize,
            child: FButton.icon(
              variant: .secondary,
              semanticsLabel: 'Fermer la figure',
              onPress: () => Navigator.pop(context),
              child: const Icon(FLucideIcons.x),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Loads a figure directly from the offline question bank.
class QuestionFigureLoader extends BytesLoader {
  /// The vector graphics data encoded by the question compiler.
  final String data;

  /// Creates a loader for the given data.
  const QuestionFigureLoader(this.data);

  @override
  Future<ByteData> loadBytes(BuildContext? context) async => ByteData.sublistView(base64Decode(data));

  @override
  int get hashCode => data.hashCode;

  @override
  bool operator ==(Object other) => other is QuestionFigureLoader && data == other.data;

  @override
  String toString() => 'Question figure';
}
