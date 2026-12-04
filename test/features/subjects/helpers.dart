import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studdybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studdybuddy/features/subjects/domain/validation/subject_rules.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

final int tColor = SubjectRules.palette.first;

final tSubject = Subject(id: 's1', name: 'Algebra', colorValue: tColor);
