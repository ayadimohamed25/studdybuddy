import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App-wide Material 3 theme built from DESIGN.md (Stitch project
/// "StudyBuddy Student Productivity App").
abstract final class AppTheme {
  // DESIGN.md color tokens.
  static const Color primary = Color(0xFF00655C);
  static const Color primaryContainer = Color(0xFF0D8075);
  static const Color onPrimaryContainer = Color(0xFFE0FFF9);
  static const Color primaryFixed = Color(0xFF95F3E5);
  static const Color secondary = Color(0xFF4E5F78);
  static const Color secondaryContainer = Color(0xFFCFE1FE);
  static const Color onSecondaryContainer = Color(0xFF53647C);
  static const Color tertiary = Color(0xFF006743);
  static const Color tertiaryContainer = Color(0xFF218159);
  static const Color background = Color(0xFFF9F9F7);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF4F4F2);
  static const Color surfaceContainer = Color(0xFFEEEEEC);
  static const Color surfaceContainerHigh = Color(0xFFE8E8E6);
  static const Color surfaceContainerHighest = Color(0xFFE2E3E1);
  static const Color onSurface = Color(0xFF1A1C1B);
  static const Color onSurfaceVariant = Color(0xFF3E4947);
  static const Color outline = Color(0xFF6E7977);
  static const Color outlineVariant = Color(0xFFBDC9C6);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color inverseSurface = Color(0xFF2F3130);

  /// Soft card shadow: 0 2px 8px -2px rgba(17, 29, 46, 0.04) in Stitch,
  /// slightly stronger here so it reads on Android.
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0F111D2E), blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x05111D2E), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const double controlHeight = 48;
  static const BorderRadius controlRadius = BorderRadius.all(
    Radius.circular(12),
  );
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(16));

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryFixed: primaryFixed,
    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    tertiary: tertiary,
    onTertiary: Colors.white,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: Color(0xFFE3FFEC),
    error: error,
    onError: Colors.white,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: background,
    onSurface: onSurface,
    onSurfaceVariant: onSurfaceVariant,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    surfaceDim: Color(0xFFDADAD8),
    surfaceBright: background,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: Color(0xFFF1F1EF),
    inversePrimary: Color(0xFF79D7C9),
    surfaceTint: Color(0xFF006A61),
  );

  /// Plus Jakarta Sans for display, headline, title and body; Inter for
  /// labels (buttons, chips, field labels).
  static TextTheme _textTheme(ColorScheme scheme) {
    final base = ThemeData(brightness: scheme.brightness).textTheme;
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base);
    final inter = GoogleFonts.interTextTheme(base);
    final themed = jakarta.copyWith(
      headlineLarge: jakarta.headlineLarge?.copyWith(
        fontSize: 26,
        height: 34 / 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      headlineMedium: jakarta.headlineMedium?.copyWith(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      headlineSmall: jakarta.headlineSmall?.copyWith(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleLarge: jakarta.titleLarge?.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: jakarta.titleMedium?.copyWith(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: jakarta.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: jakarta.bodyMedium?.copyWith(
        fontSize: 14,
        height: 22 / 14,
        color: scheme.onSurfaceVariant,
      ),
      bodySmall: jakarta.bodySmall?.copyWith(fontSize: 13, height: 18 / 13),
      labelLarge: inter.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.14,
      ),
      labelMedium: inter.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.24,
      ),
      labelSmall: inter.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.44,
      ),
    );
    return themed.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
  }

  static ThemeData get light => _build(_lightScheme);

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.dark),
  );

  static ThemeData _build(ColorScheme scheme) {
    final textTheme = _textTheme(scheme);
    final isLight = scheme.brightness == Brightness.light;
    final fieldFill = isLight
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerHigh;
    final cardColor = isLight
        ? scheme.surfaceContainerLowest
        : scheme.surfaceContainer;

    OutlineInputBorder border([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(borderRadius: controlRadius, borderSide: side);

    final buttonText = textTheme.labelLarge?.copyWith(fontSize: 15);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      // Filled fields, no border; a 2 px ring shows focus and errors.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        prefixIconColor: scheme.secondary,
        suffixIconColor: scheme.secondary,
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        border: border(),
        enabledBorder: border(),
        disabledBorder: border(),
        focusedBorder: border(BorderSide(color: scheme.primary, width: 2)),
        errorBorder: border(BorderSide(color: scheme.error)),
        focusedErrorBorder: border(BorderSide(color: scheme.error, width: 2)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(controlHeight),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: buttonText,
          elevation: 1,
          shadowColor: const Color(0x33111D2E),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHigh,
          foregroundColor: scheme.onSurface,
          minimumSize: const Size.fromHeight(controlHeight),
          side: BorderSide.none,
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        extendedTextStyle: textTheme.labelLarge,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: const Color(0x66111D2E),
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: controlRadius),
        textStyle: textTheme.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: const RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}
