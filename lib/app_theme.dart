import 'package:flutter/material.dart';

/// Open Door's plum and apricot colors and the theme built from them.
/// Every text and background pairing meets WCAG AA contrast.
class AppTheme {
  /// Deep plum for the bottom bar, buttons, and headers.
  static const Color plum = Color(0xFF4A2A7A);

  /// Warm apricot accent for the selected tab, requests, and highlights.
  static const Color apricot = Color(0xFFF6B26B);

  /// Dark brown for text and icons on apricot.
  static const Color onApricot = Color(0xFF3A2410);

  /// Warm off-white page background.
  static const Color ivory = Color(0xFFFAF6F1);

  /// Light plum tint for chips, avatars, and card borders.
  static const Color plumTint = Color(0xFFEEE6F7);

  /// Main text color.
  static const Color ink = Color(0xFF1E1A22);

  /// Secondary text color.
  static const Color muted = Color(0xFF5D5766);

  /// The app's theme, used by every screen.
  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: plum,
      onPrimary: Colors.white,
      primaryContainer: plumTint,
      onPrimaryContainer: plum,
      secondary: apricot,
      onSecondary: onApricot,
      secondaryContainer: apricot,
      onSecondaryContainer: onApricot,
      tertiary: apricot,
      onTertiary: onApricot,
      tertiaryContainer: apricot,
      onTertiaryContainer: onApricot,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: muted,
      outlineVariant: plumTint,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: plumTint,
      surfaceContainerHighest: plumTint,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: ivory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: plum,
        indicatorColor: apricot,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? onApricot
                : Colors.white,
          ),
        ),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: apricot,
        foregroundColor: onApricot,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
      ),
    );
  }
}
