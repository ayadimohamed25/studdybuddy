import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // TODO(developer): activate Firebase App Check (firebase_app_check) before
  // the AI study tools feature. Needs provider setup in the Firebase console.

  await initDependencies();
  runApp(const App());
}
