import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Registers every dependency. Call once in `main()` after Firebase is ready.
Future<void> initDependencies() async {
  // External
  sl
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );

  // Repositories (lazy singletons): added per feature spec.
  // Use cases (lazy singletons): added per feature spec.
  // Cubits (factories): added per feature spec.
}
