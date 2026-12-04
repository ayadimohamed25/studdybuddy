import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studdybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studdybuddy/features/subjects/presentation/widgets/subjects_view.dart';

import '../../helpers.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late MockSubjectsCubit cubit;

  setUp(() => cubit = MockSubjectsCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<SubjectsCubit>.value(
        value: cubit,
        child: const SubjectsView(),
      ),
    ),
  );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const SubjectsState(status: SubjectsStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('the empty state shows the create button (AC1)', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const SubjectsState(status: SubjectsStatus.success));

    await pumpView(tester);

    expect(find.text('Create your first subject'), findsOneWidget);
  });

  testWidgets('a loaded list shows each subject and the FAB', (tester) async {
    when(() => cubit.state).thenReturn(
      SubjectsState(status: SubjectsStatus.success, subjects: [tSubject]),
    );

    await pumpView(tester);

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('New subject'), findsOneWidget);
  });

  testWidgets('a load error shows the message and a retry button', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpView(tester);

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
