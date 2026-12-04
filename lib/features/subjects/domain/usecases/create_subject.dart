import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validation/subject_rules.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) {
    final error = SubjectRules.name(name) ?? SubjectRules.color(colorValue);
    if (error != null) throw ValidationFailure(error);
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
