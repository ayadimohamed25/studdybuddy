import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';
import 'package:studdybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studdybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studdybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

/// A note long enough for AI tools (≥ 200 characters).
final tLongNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'Limits',
  content: 'A limit describes the value a function approaches. ' * 5,
  updatedAt: DateTime(2026, 12, 4),
);

/// A note too short for AI tools.
const tShortNote = Note(
  id: 'n2',
  subjectId: 's1',
  title: 'Quick idea',
  content: 'Too short.',
);

const tSummary = '- Point one\n- Point two\n- Point three';

/// Five questions; the correct answer is option [i % 4] for question i.
final tQuiz = [
  for (var i = 0; i < 5; i++)
    QuizQuestion(
      question: 'Question ${i + 1}?',
      options: const ['Alpha', 'Beta', 'Gamma', 'Delta'],
      correctIndex: i % 4,
      explanation: 'Because ${i + 1}.',
    ),
];

final tFlashcards = [
  for (var i = 0; i < 8; i++)
    Flashcard(front: 'Front ${i + 1}', back: 'Back ${i + 1}'),
];
