import 'package:equatable/equatable.dart';

enum NoteEditorStatus {
  initial,
  loading,

  /// Loading failed: the page offers a retry.
  loadFailure,

  /// The note no longer exists: the page shows why and goes back.
  notFound,
  ready,
  saving,
  saved,
  deleted,

  /// Saving or deleting failed: the text stays, plus a snackbar.
  actionFailure,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.isNew = true,
    this.title = '',
    this.content = '',
    this.originalTitle = '',
    this.originalContent = '',
    this.titleError,
    this.contentError,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final bool isNew;
  final String title;
  final String content;

  /// Last saved text, to know whether there are unsaved changes.
  final String originalTitle;
  final String originalContent;

  final String? titleError;
  final String? contentError;
  final String? errorMessage;

  bool get isDirty => title != originalTitle || content != originalContent;

  /// The errors are cleared unless passed again.
  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? title,
    String? content,
    String? originalTitle,
    String? originalContent,
    String? titleError,
    String? contentError,
    String? errorMessage,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      isNew: isNew,
      title: title ?? this.title,
      content: content ?? this.content,
      originalTitle: originalTitle ?? this.originalTitle,
      originalContent: originalContent ?? this.originalContent,
      titleError: titleError,
      contentError: contentError,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isNew,
    title,
    content,
    originalTitle,
    originalContent,
    titleError,
    contentError,
    errorMessage,
  ];
}
