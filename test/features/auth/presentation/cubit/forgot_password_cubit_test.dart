import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() => sendPasswordReset = MockSendPasswordReset());

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, sent] when the request succeeds',
    setUp: () => when(
      () => sendPasswordReset(email: any(named: 'email')),
    ).thenAnswer((_) async {}),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit('ana@mail.com'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(status: ForgotPasswordStatus.sent),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when there is no connection',
    setUp: () => when(
      () => sendPasswordReset(email: any(named: 'email')),
    ).thenThrow(const NetworkFailure('No connection. Try again.')),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit('ana@mail.com'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits an email error and makes no call when the email is invalid',
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit('nope'),
    expect: () => const [
      ForgotPasswordState(emailError: 'Enter a valid email'),
    ],
    verify: (_) =>
        verifyNever(() => sendPasswordReset(email: any(named: 'email'))),
  );
}
