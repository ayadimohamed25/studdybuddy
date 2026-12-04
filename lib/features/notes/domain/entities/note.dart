import 'package:equatable/equatable.dart';

/// A title and text body written by the student, inside one subject.
class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// AI summary, set by F3.
  final String? summary;

  /// `null` for a moment after a save, until the server sets the time.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    updatedAt,
  ];
}
