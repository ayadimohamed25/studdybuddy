import 'package:equatable/equatable.dart';

/// A title and text body written by the student, inside one subject.
class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// AI summary, set by F3: one bullet point per line.
  final String? summary;

  /// When [summary] was generated.
  final DateTime? summaryUpdatedAt;

  /// `null` for a moment after a save, until the server sets the time.
  final DateTime? updatedAt;

  /// The note was edited after its summary was generated (F3 AC5).
  bool get hasStaleSummary {
    final summaryAt = summaryUpdatedAt;
    final editedAt = updatedAt;
    if (summary == null || summaryAt == null || editedAt == null) return false;
    return editedAt.isAfter(summaryAt);
  }

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    summaryUpdatedAt,
    updatedAt,
  ];
}
