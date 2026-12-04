import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studdybuddy/features/auth/presentation/widgets/profile_view.dart';

import '../../helpers.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockProfileCubit cubit;

  setUp(() => cubit = MockProfileCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<ProfileCubit>.value(
        value: cubit,
        child: const ProfileView(),
      ),
    ),
  );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a load error shows the message and a retry button', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const ProfileState(
        status: ProfileStatus.loadFailure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpView(tester);

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows the name and the read-only email (AC10)', (tester) async {
    whenListen(
      cubit,
      Stream.value(
        const ProfileState(status: ProfileStatus.ready, user: tUser),
      ),
      initialState: const ProfileState(status: ProfileStatus.loading),
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ana@mail.com'), findsOneWidget);
    final email = tester.widget<TextField>(
      find.widgetWithText(TextField, 'ana@mail.com'),
    );
    expect(email.readOnly, isTrue);
  });
}
