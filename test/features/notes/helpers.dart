import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';
import 'package:studdybuddy/features/notes/domain/repositories/notes_repository.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

final tNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'Limits',
  content: 'A limit describes...',
  updatedAt: DateTime(2026, 12, 4),
);
