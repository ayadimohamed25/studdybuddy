import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studdybuddy/features/notes/presentation/widgets/notes_view.dart';

import '../../../subjects/helpers.dart';
import '../../helpers.dart';

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

void main() {
  late MockNotesCubit cubit;

  setUp(() => cubit = MockNotesCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<NotesCubit>.value(
        value: cubit,
        child: const NotesView(subjectId: 's1'),
      ),
    ),
  );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const NotesState(status: NotesStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('a load error shows the message and a retry button', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpView(tester);

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('no notes shows the empty state with New note (AC7)', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(NotesState(status: NotesStatus.success, subject: tSubject));

    await pumpView(tester);

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a note tile shows its title, content and edit date (AC6)', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(NotesState(status: NotesStatus.success, notes: [tNote]));

    await pumpView(tester);

    expect(find.text('Limits'), findsOneWidget);
    expect(find.text('A limit describes...'), findsOneWidget);
    expect(find.textContaining('Edited'), findsOneWidget);
  });
}
