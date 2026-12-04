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

import '../../features/auth/helpers.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late StreamController<AppUser?> authState;

  setUp(() {
    authState = StreamController<AppUser?>.broadcast();
    sl.registerFactory(() => LoginCubit(MockSignIn()));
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
