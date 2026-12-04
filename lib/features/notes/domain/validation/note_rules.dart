/// Rules for a note's title and content.
abstract final class NoteRules {
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  static String? title(String value) {
    final length = value.trim().length;
    if (length == 0) return 'Title is required';
    if (length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or fewer';
    }
    return null;
  }

  static String? content(String value) {
    if (value.length > maxContentLength) {
      return 'Content must be 20 000 characters or fewer';
    }
    return null;
  }
}
