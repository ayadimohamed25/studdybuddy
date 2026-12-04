import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validation/subject_rules.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) {
    final error = SubjectRules.name(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
