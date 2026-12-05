import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}/notes/{noteId}`:
/// title, content, summary?, summaryUpdatedAt?, createdAt, updatedAt.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: (map['summaryUpdatedAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  /// Map written when the note is created.
  static Map<String, Object?> createMap({
    required String title,
    required String content,
  }) => {
    'title': title,
    'content': content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Map written when the note is edited. Leaves `summary` untouched.
  static Map<String, Object?> updateMap({
    required String title,
    required String content,
  }) => {
    'title': title,
    'content': content,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Map written when an AI summary is saved. Leaves `updatedAt` untouched,
  /// so `updatedAt > summaryUpdatedAt` means the note changed since (F3 AC5).
  static Map<String, Object?> summaryMap(String summary) => {
    'summary': summary,
    'summaryUpdatedAt': FieldValue.serverTimestamp(),
  };

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
