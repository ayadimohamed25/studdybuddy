import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/register.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/register_state.dart';

import '../../helpers.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;

  setUp(() => register = MockRegister());

  When<Future<AppUser>> stubRegister() => when(
    () => register(
      name: any(named: 'name'),
      email: any(named: 'email'),
      password: any(named: 'password'),
      confirmPassword: any(named: 'confirmPassword'),
    ),
  );

  Future<void> submitValid(RegisterCubit cubit) => cubit.submit(
    name: 'Ana',
    email: 'ana@mail.com',
    password: 'secret12',
    confirmPassword: 'secret12',
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when the account is created',
    setUp: () => stubRegister().thenAnswer((_) async => tUser),
    build: () => RegisterCubit(register),
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the email is already used',
    setUp: () => stubRegister().thenThrow(
      const AuthFailure('This email is already used'),
    ),
    build: () => RegisterCubit(register),
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits an error per invalid field and makes no call',
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.submit(
      name: 'A',
      email: 'nope',
      password: 'short',
      confirmPassword: 'other',
    ),
    expect: () => const [
      RegisterState(
        nameError: 'Name must be 2 to 40 characters',
        emailError: 'Enter a valid email',
        passwordError: 'Password must be at least 8 characters',
        confirmPasswordError: 'Passwords do not match',
      ),
    ],
    verify: (_) => verifyNever(
      () => register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ),
  );
}
