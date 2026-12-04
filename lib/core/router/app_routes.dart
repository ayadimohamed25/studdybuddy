/// Route paths from docs/product/features.md (Screen map).
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  /// Routes a signed-out user may open.
  static const Set<String> public = {login, register, forgotPassword};

  static String subject(String subjectId) => '$subjects/$subjectId';

  static String newNote(String subjectId) => '${subject(subjectId)}/notes/new';

  static String note(String subjectId, String noteId) =>
      '${subject(subjectId)}/notes/$noteId';

  static String study(String subjectId, String noteId) =>
      '${note(subjectId, noteId)}/study';
}
