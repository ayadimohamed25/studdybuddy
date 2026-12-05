/// Rules for a subject's name and color.
abstract final class SubjectRules {
  static const int maxNameLength = 40;

  /// The fixed palette of 8 subject colors (ARGB): the DESIGN.md subject
  /// accents. Only new subjects are checked against it; subjects created
  /// with an earlier palette keep their stored color.
  static const List<int> palette = [
    0xFF2D8A61, // Sage
    0xFFD96B43, // Terracotta
    0xFF486581, // Periwinkle
    0xFFC07D1E, // Mustard
    0xFF0D8075, // Teal
    0xFF8B5A8C, // Plum
    0xFFB5526A, // Rose
    0xFF5B5FA8, // Indigo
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
