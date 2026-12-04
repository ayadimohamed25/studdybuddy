import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/update_display_name.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName updateDisplayName;

  setUp(() {
    repository = MockAuthRepository();
    updateDisplayName = UpdateDisplayName(repository);
  });

  test('updates the trimmed display name', () async {
    const updated = AppUser(
      id: 'uid-1',
      email: 'ana@mail.com',
      displayName: 'Ana B',
    );
    when(
      () => repository.updateDisplayName('Ana B'),
    ).thenAnswer((_) async => updated);

    final user = await updateDisplayName('  Ana B ');

    expect(user, updated);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.updateDisplayName(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => updateDisplayName('Ana B'), throwsA(isA<NetworkFailure>()));
  });

  test('throws ValidationFailure on a 1-character name, no call', () {
    expect(() => updateDisplayName('A'), throwsA(isA<ValidationFailure>()));
    verifyNever(() => repository.updateDisplayName(any()));
  });
}
