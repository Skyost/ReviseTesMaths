import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revise_tes_maths/model/pedagogy/grade.dart';
import 'package:revise_tes_maths/model/pedagogy/questions/database.dart';

/// The chapters of the current grade, in course order.
final chapterListProvider = StreamProvider<List<Chapter>>((ref) {
  final String? gradeId = ref.watch(currentGradeProvider.select((grade) => grade.value?.id));
  return gradeId == null ? Stream.value(const []) : ref.watch(questionDaoProvider).watchChapters(gradeId);
});

/// Represents a chapter.
class Chapter extends Equatable {
  /// The grade id.
  final String gradeId;

  /// The unique identifier of the chapter.
  final String id;

  /// The name of the chapter.
  final String name;

  /// The icon of the chapter.
  final int iconCodePoint;

  /// A short description of the chapter, if any.
  final String? description;

  /// The number of questions in this chapter.
  final int questionCount;

  /// Creates a new chapter instance.
  const Chapter({
    required this.gradeId,
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.description,
    this.questionCount = 0,
  });

  /// Reads a chapter of the given grade from the API.
  Chapter.fromJson(String gradeId, Map<String, dynamic> json)
    : this(
        gradeId: gradeId,
        id: json['id'] as String,
        name: json['name'] as String,
        iconCodePoint: json['icon'] as int,
        description: json['description'] as String?,
        questionCount: (json['questions'] as List<Object?>).length,
      );

  @override
  List<Object?> get props => [gradeId, id, name, iconCodePoint, description, questionCount];
}
