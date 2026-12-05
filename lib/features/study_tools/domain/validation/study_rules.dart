import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';

/// Rules for using AI study tools on a note.
abstract final class StudyRules {
  static const String tooShortMessage =
      'Write at least ${AiConfig.minNoteLength} characters to use AI tools';

  /// A note needs enough content for useful AI output (F3 AC2).
  static bool canUseAi(Note note) =>
      note.content.trim().length >= AiConfig.minNoteLength;
}
