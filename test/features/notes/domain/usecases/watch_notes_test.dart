import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/watch_notes.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late WatchNotes watchNotes;

  setUp(() {
    repository = MockNotesRepository();
    watchNotes = WatchNotes(repository);
  });

  test('emits the note lists of the subject', () {
    when(
      () => repository.watchNotes('s1'),
    ).thenAnswer((_) => Stream.value([tNote]));

    expect(watchNotes('s1'), emits([tNote]));
  });

  test('forwards errors from the repository stream', () {
    when(
      () => repository.watchNotes(any()),
    ).thenAnswer((_) => Stream.error(const NetworkFailure('offline')));

    expect(watchNotes('s1'), emitsError(isA<NetworkFailure>()));
  });
}
