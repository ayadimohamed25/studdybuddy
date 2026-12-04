import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import 'app_routes.dart';
import 'auth_state_listenable.dart';

/// Builds the app router. A signed-out user is sent to /login; a signed-in
/// user who opens /login or /register is sent to /subjects.
GoRouter createAppRouter(AuthStateListenable authState) {
  return GoRouter(
    initialLocation: AppRoutes.subjects,
    refreshListenable: authState,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (!authState.isSignedIn) {
        return AppRoutes.public.contains(location) ? null : AppRoutes.login;
      }
      if (location == AppRoutes.login || location == AppRoutes.register) {
        return AppRoutes.subjects;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage()),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (_, _) => const SubjectsPage(),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (_, state) =>
                NotesPage(subjectId: state.pathParameters['subjectId']!),
            routes: [
              // Declared before ':noteId' so "new" is not read as an id.
              GoRoute(
                path: 'notes/new',
                builder: (_, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId']!,
                ),
              ),
              GoRoute(
                path: 'notes/:noteId',
                builder: (_, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId']!,
                  noteId: state.pathParameters['noteId'],
                ),
                routes: [
                  // TODO(developer): replace with the study hub in F3.
                  GoRoute(
                    path: 'study',
                    builder: (_, _) => const _PlaceholderPage('Study hub'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Temporary screen shown until the real page exists.
class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
