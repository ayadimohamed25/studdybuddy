import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/app.dart';
import 'package:studdybuddy/core/di/injection.dart';
import 'package:studdybuddy/core/router/app_router.dart';
import 'package:studdybuddy/core/router/auth_state_listenable.dart';
import 'package:studdybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studdybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studdybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studdybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studdybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';

import '../../features/auth/helpers.dart';

class MockSignIn extends Mock implements SignIn {}

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

void main() {
  late StreamController<AppUser?> authState;

  setUp(() {
    authState = StreamController<AppUser?>.broadcast();
    final watchSubjects = MockWatchSubjects();
    when(watchSubjects.call).thenAnswer((_) => Stream.value(const <Subject>[]));
    sl
      ..registerFactory(() => LoginCubit(MockSignIn()))
      ..registerFactory(
        () => SubjectsCubit(
          watchSubjects,
          MockCreateSubject(),
          MockRenameSubject(),
          MockDeleteSubject(),
          MockCountSubjectNotes(),
        ),
      );
  });

  tearDown(() async {
    await authState.close();
    await sl.reset();
  });

  Future<void> pumpApp(WidgetTester tester, {AppUser? initialUser}) async {
    final router = createAppRouter(
      AuthStateListenable(authState.stream, initialUser: initialUser),
    );
    await tester.pumpWidget(App(router: router));
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out user opens on the login page (AC8)', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Subjects'), findsNothing);
  });

  testWidgets('a restored session opens on /subjects, not /login (AC7)', (
    tester,
  ) async {
    await pumpApp(tester, initialUser: tUser);

    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Subjects'), findsWidgets);
  });

  testWidgets('signing in moves from /login to /subjects (AC4)', (
    tester,
  ) async {
    await pumpApp(tester);

    authState.add(tUser);
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsWidgets);
  });

  testWidgets('signing out sends a protected screen back to /login (AC12)', (
    tester,
  ) async {
    await pumpApp(tester, initialUser: tUser);

    authState.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
