import 'package:flutter/material.dart';

/// App-wide Material 3 theme.
abstract final class AppTheme {
  /// Primary brand color from DESIGN.md.
  static const Color _seed = Color(0xFF004AC6);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
  );
}
