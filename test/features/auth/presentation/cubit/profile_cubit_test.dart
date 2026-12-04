import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studdybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/profile_state.dart';

import '../../helpers.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockGetCurrentUser getCurrentUser;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  const renamed = AppUser(
    id: 'uid-1',
    email: 'ana@mail.com',
    displayName: 'Ana B',
  );
  const ready = ProfileState(status: ProfileStatus.ready, user: tUser);

  setUp(() {
    getCurrentUser = MockGetCurrentUser();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  ProfileCubit build() =>
      ProfileCubit(getCurrentUser, updateDisplayName, signOut);

  group('load', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, ready] with the user',
      setUp: () => when(() => getCurrentUser()).thenAnswer((_) async => tUser),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [ProfileState(status: ProfileStatus.loading), ready],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, loadFailure] when loading fails',
      setUp: () => when(
        () => getCurrentUser(),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(
          status: ProfileStatus.loadFailure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, saved] with the new name',
      setUp: () =>
          when(() => updateDisplayName(any())).thenAnswer((_) async => renamed),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('Ana B'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: tUser),
        ProfileState(status: ProfileStatus.saved, user: renamed),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, actionFailure] and keeps the user when saving fails',
      setUp: () => when(
        () => updateDisplayName(any()),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('Ana B'),
      expect: () => const [
        ProfileState(status: ProfileStatus.saving, user: tUser),
        ProfileState(
          status: ProfileStatus.actionFailure,
          user: tUser,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits a name error and makes no call when the name is too short',
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('A'),
      expect: () => const [
        ProfileState(
          status: ProfileStatus.ready,
          user: tUser,
          nameError: 'Name must be 2 to 40 characters',
        ),
      ],
      verify: (_) => verifyNever(() => updateDisplayName(any())),
    );
  });

  group('signOut', () {
    blocTest<ProfileCubit, ProfileState>(
      'calls SignOut and emits nothing on success (the router redirects)',
      setUp: () => when(() => signOut()).thenAnswer((_) async {}),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.signOut(),
      expect: () => const <ProfileState>[],
      verify: (_) => verify(() => signOut()).called(1),
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits actionFailure when sign out fails',
      setUp: () => when(
        () => signOut(),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.signOut(),
      expect: () => const [
        ProfileState(
          status: ProfileStatus.actionFailure,
          user: tUser,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
