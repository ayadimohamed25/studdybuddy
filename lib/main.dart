import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/router/auth_state_listenable.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/domain/usecases/watch_auth_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // TODO(developer): activate Firebase App Check (firebase_app_check) before
  // the AI study tools feature. Needs provider setup in the Firebase console.

  await initDependencies();

  // Wait for the restored session so a signed-in user opens straight on
  // /subjects and never sees /login (AC7).
  final watchAuthState = sl<WatchAuthState>();
  final initialUser = await _firstAuthState(watchAuthState);
  final router = createAppRouter(
    AuthStateListenable(watchAuthState(), initialUser: initialUser),
  );

  runApp(App(router: router));
}

Future<AppUser?> _firstAuthState(WatchAuthState watchAuthState) async {
  try {
    return await watchAuthState().first.timeout(
      const Duration(seconds: 5),
      onTimeout: () => null,
    );
  } on Object {
    return null;
  }
}
