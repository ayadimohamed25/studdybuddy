import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/login_state.dart';

import '../../helpers.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  setUp(() => signIn = MockSignIn());

  When<Future<AppUser>> stubSignIn() => when(
    () => signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign in succeeds',
    setUp: () => stubSignIn().thenAnswer((_) async => tUser),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'ana@mail.com', password: 'secret12'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the message when credentials are wrong',
    setUp: () =>
        stubSignIn().thenThrow(const AuthFailure('Wrong email or password')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'ana@mail.com', password: 'bad-pass'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits field errors and makes no call when fields are invalid',
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'nope', password: ''),
    expect: () => const [
      LoginState(
        emailError: 'Enter a valid email',
        passwordError: 'Password is required',
      ),
    ],
    verify: (_) => verifyNever(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ),
  );
}
