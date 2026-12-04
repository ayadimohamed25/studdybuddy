import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route paths from docs/product/features.md (Screen map).
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';
}

// TODO(developer): add the auth redirect and refreshListenable when the
// auth-profile spec is implemented (docs/architecture.md § 7).
// TODO(developer): replace each _PlaceholderPage with the real page as its
// feature spec is implemented.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (_, _) => const _PlaceholderPage('Login'),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, _) => const _PlaceholderPage('Register'),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (_, _) => const _PlaceholderPage('Forgot password'),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (_, _) => const _PlaceholderPage('Profile'),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (_, _) => const _PlaceholderPage('Subjects'),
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
