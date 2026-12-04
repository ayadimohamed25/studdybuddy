/// Rules for a subject's name and color.
abstract final class SubjectRules {
  static const int maxNameLength = 40;

  /// The fixed palette of 8 subject colors (ARGB).
  static const List<int> palette = [
    0xFF2563EB, // Blue
    0xFF059669, // Emerald
    0xFFD97706, // Amber
    0xFFE11D48, // Rose
    0xFF7C3AED, // Violet
    0xFF0891B2, // Cyan
    0xFFEA580C, // Orange
    0xFF475569, // Slate
  ];

  static String? name(String value) {
    final length = value.trim().length;
    if (length == 0) return 'Name is required';
    if (length > maxNameLength) {
      return 'Name must be $maxNameLength characters or fewer';
    }
    return null;
  }

  static String? color(int value) {
    if (!palette.contains(value)) return 'Pick a color from the list';
    return null;
  }
}
