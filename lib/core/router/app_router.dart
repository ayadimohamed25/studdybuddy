import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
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
      // TODO(developer): replace each _PlaceholderPage with the real page as
      // its feature spec is implemented.
      GoRoute(
        path: AppRoutes.subjects,
        builder: (_, _) =>
            const _PlaceholderPage('Subjects', showProfileAction: true),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (_, _) => const _PlaceholderPage('Subject notes'),
            routes: [
              GoRoute(
                path: 'notes/new',
                builder: (_, _) => const _PlaceholderPage('New note'),
              ),
              GoRoute(
                path: 'notes/:noteId',
                builder: (_, _) => const _PlaceholderPage('Edit note'),
                routes: [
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
  const _PlaceholderPage(this.title, {this.showProfileAction = false});

  final String title;
  final bool showProfileAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (showProfileAction)
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.push(AppRoutes.profile),
            ),
        ],
      ),
      body: Center(child: Text(title)),
    );
  }
}
