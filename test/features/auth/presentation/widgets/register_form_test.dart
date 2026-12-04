import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studdybuddy/features/auth/presentation/widgets/register_form.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit cubit;

  setUp(() => cubit = MockRegisterCubit());

  Future<void> pumpForm(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<RegisterCubit>.value(
        value: cubit,
        child: const RegisterForm(),
      ),
    ),
  );

  testWidgets('shows a progress indicator and disables the button while '
      'loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const RegisterState(status: RegisterStatus.loading));

    await pumpForm(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error in a snackbar when the email is used (AC2)', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.value(
        const RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ),
      initialState: const RegisterState(),
    );

    await pumpForm(tester);
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows each field error under its field (AC3)', (tester) async {
    when(() => cubit.state).thenReturn(
      const RegisterState(
        nameError: 'Name must be 2 to 40 characters',
        confirmPasswordError: 'Passwords do not match',
      ),
    );

    await pumpForm(tester);

    expect(find.text('Name must be 2 to 40 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
