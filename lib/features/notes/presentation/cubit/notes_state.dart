import 'package:equatable/equatable.dart';

import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.subject,
    this.errorMessage,
    this.actionError,
  });

  final NotesStatus status;
  final List<Note> notes;

  /// The open subject, for its name in the app bar. `null` until loaded.
  final Subject? subject;

  /// Why the notes could not load (shown with a retry button).
  final String? errorMessage;

  /// Why a rename or delete failed (shown in a snackbar).
  final String? actionError;

  @override
  List<Object?> get props => [
    status,
    notes,
    subject,
    errorMessage,
    actionError,
  ];
}
