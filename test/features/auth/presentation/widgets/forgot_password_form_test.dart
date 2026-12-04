import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studdybuddy/features/auth/presentation/widgets/forgot_password_form.dart';

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

void main() {
  late MockForgotPasswordCubit cubit;

  setUp(() => cubit = MockForgotPasswordCubit());

  Future<void> pumpForm(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<ForgotPasswordCubit>.value(
        value: cubit,
        child: const ForgotPasswordForm(),
      ),
    ),
  );

  testWidgets('shows a progress indicator and disables Send link while '
      'loading', (tester) async {
    when(() => cubit.state).thenReturn(
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
    );

    await pumpForm(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error in a snackbar when sending fails', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.value(
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ),
      initialState: const ForgotPasswordState(),
    );

    await pumpForm(tester);
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows the same sent message for any email (AC9)', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(const ForgotPasswordState(status: ForgotPasswordStatus.sent));

    await pumpForm(tester);

    expect(find.text(ForgotPasswordForm.sentMessage), findsOneWidget);
  });
}
