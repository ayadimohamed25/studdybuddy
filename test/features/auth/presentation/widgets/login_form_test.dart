import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studdybuddy/features/auth/presentation/widgets/login_form.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit cubit;

  setUp(() => cubit = MockLoginCubit());

  Future<void> pumpForm(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<LoginCubit>.value(
        value: cubit,
        child: const LoginForm(),
      ),
    ),
  );

  testWidgets('shows a progress indicator and disables Sign in while loading', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(const LoginState(status: LoginStatus.loading));

    await pumpForm(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error in a snackbar when sign in fails', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.value(
        const LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ),
      initialState: const LoginState(),
    );

    await pumpForm(tester);
    await tester.pump();

    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows field errors under their fields', (tester) async {
    when(() => cubit.state).thenReturn(
      const LoginState(
        emailError: 'Enter a valid email',
        passwordError: 'Password is required',
      ),
    );

    await pumpForm(tester);

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
