import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/watch_subjects.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late WatchSubjects watchSubjects;

  setUp(() {
    repository = MockSubjectsRepository();
    watchSubjects = WatchSubjects(repository);
  });

  test('emits the subject lists from the repository', () {
    when(
      () => repository.watchSubjects(),
    ).thenAnswer((_) => Stream.value([tSubject]));

    expect(watchSubjects(), emits([tSubject]));
  });

  test('forwards errors from the repository stream', () {
    when(
      () => repository.watchSubjects(),
    ).thenAnswer((_) => Stream.error(const NetworkFailure('offline')));

    expect(watchSubjects(), emitsError(isA<NetworkFailure>()));
  });
}
