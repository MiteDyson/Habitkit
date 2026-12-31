import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppStyle { standard, cartoon }

/// Tailwind CSS color system — matches the original HabitKit app.
/// Dark mode uses 400-shade, light mode uses 500-shade.
class TailwindColors {
  TailwindColors._();

  /// Tailwind color name → dark-mode color (400 shade)
  static const Map<String, Color> darkMode400 = {
    'slate': Color(0xFF94a3b8),
    'gray': Color(0xFF9ca3af),
    'zinc': Color(0xFF9ca3af),
    'neutral': Color(0xFFa3a3a3),
    'stone': Color(0xFFa8a29e),
    'red': Color(0xFFf87171),
    'orange': Color(0xFFfb923c),
    'amber': Color(0xFFfbbf24),
    'yellow': Color(0xFFfacc15),
    'lime': Color(0xFFa3e635),
    'green': Color(0xFF4ade80),
    'emerald': Color(0xFF34d399),
    'teal': Color(0xFF2dd4bf),
    'cyan': Color(0xFF22d3ee),
    'sky': Color(0xFF38bdf8),
    'blue': Color(0xFF60a5fa),
    'indigo': Color(0xFF818cf8),
    'violet': Color(0xFFa78bfa),
    'purple': Color(0xFFc084fc),
    'fuchsia': Color(0xFFe879f9),
    'pink': Color(0xFFf472b6),
    'rose': Color(0xFFfb7185),
  };

  /// Tailwind color name → light-mode color (500 shade)
  static const Map<String, Color> lightMode500 = {
    'slate': Color(0xFF64748b),
    'gray': Color(0xFF6b7280),
    'zinc': Color(0xFF71717a),
    'neutral': Color(0xFF737373),
    'stone': Color(0xFF78716c),
    'red': Color(0xFFef4444),
    'orange': Color(0xFFf97316),
    'amber': Color(0xFFf59e0b),
    'yellow': Color(0xFFeab308),
    'lime': Color(0xFF84cc16),
    'green': Color(0xFF22c55e),
    'emerald': Color(0xFF10b981),
    'teal': Color(0xFF14b8a6),
    'cyan': Color(0xFF06b6d4),
    'sky': Color(0xFF0ea5e9),
    'blue': Color(0xFF3b82f6),
    'indigo': Color(0xFF6366f1),
    'violet': Color(0xFF8b5cf6),
    'purple': Color(0xFFa855f7),
    'fuchsia': Color(0xFFd946ef),
    'pink': Color(0xFFec4899),
    'rose': Color(0xFFf43f5e),
  };

  /// Ordered list of Tailwind color names for the color picker.
  static const List<String> colorNames = [
    'red',
    'orange',
    'amber',
    'yellow',
    'lime',
    'green',
    'emerald',
    'teal',
    'cyan',
    'sky',
    'blue',
    'indigo',
    'violet',
    'purple',
    'fuchsia',
    'pink',
    'rose',
    'slate',
    'gray',
    'zinc',
    'neutral',
    'stone',
  ];

  /// Returns the base color for a given Tailwind name and brightness.
  static Color getBaseColor(String colorName, {bool isDark = true}) {
    if (isDark) {
      return darkMode400[colorName] ?? darkMode400['blue']!;
    } else {
      return lightMode500[colorName] ?? lightMode500['blue']!;
    }
  }

  /// Returns a color with alpha scaled by completion ratio [0, 1].
  /// At ratio 0 → ~6% alpha (faintly visible).
  /// At ratio 1 → full alpha.
  /// Matches CompletionHandling.getShadeByInput from the original app.
  static Color getShade(
    String colorName,
    double completionRatio, {
    bool isDark = true,
  }) {
    final baseColor = getBaseColor(colorName, isDark: isDark);
    final ratio = completionRatio.clamp(0.0, 1.0);
    // ratio: 0.0 means empty cell, 1.0 means fully completed
    final alpha =
        ratio == 0.0
            ? (isDark ? 40 : 50)
            : (ratio * 255).toInt().clamp(30, 255);
    return baseColor.withAlpha(alpha);
  }

  /// Resolves a hex Color to the closest Tailwind color name.
  static String colorToName(Color color, {bool isDark = true}) {
    final map = isDark ? darkMode400 : lightMode500;
    String closest = 'blue';
    double minDist = 999999.0;
    for (final entry in map.entries) {
      final c = entry.value;
      final dist =
          ((c.r - color.r).abs() +
              (c.g - color.g).abs() +
              (c.b - color.b).abs());
      if (dist < minDist) {
        minDist = dist;
        closest = entry.key;
      }
    }
    return closest;
  }

  /// Returns the Color for a Tailwind name (light-mode 500 shade, suitable for habitColors).
  static Color nameToColor(String name) {
    return lightMode500[name] ?? lightMode500['blue']!;
  }
}

class AppTheme {
  static const Color purple = Color(0xFF8b5cf6);
  static const Color purpleDark = Color(0xFF7c3aed);
  static const Color purpleBg = Color(0xFF1e1535);

  static const List<Color> habitColors = [
    Color(0xFFef4444),
    Color(0xFFf97316),
    Color(0xFFeab308),
    Color(0xFF84cc16),
    Color(0xFF22c55e),
    Color(0xFF10b981),
    Color(0xFF14b8a6),
    Color(0xFF06b6d4),
    Color(0xFF3b82f6),
    Color(0xFF6366f1),
    Color(0xFF8b5cf6),
    Color(0xFFa855f7),
    Color(0xFFd946ef),
    Color(0xFFec4899),
    Color(0xFFf43f5e),
    Color(0xFFfb7185),
    Color(0xFF9ca3af),
    Color(0xFF6b7280),
  ];

  static List<IconData> habitIcons = [
    LucideIcons.activity300,
    LucideIcons.alarmClock300,
    LucideIcons.apple300,
    LucideIcons.bedDouble300,
    LucideIcons.wallet300,
    LucideIcons.heartHandshake300,
    LucideIcons.flower2300,
    LucideIcons.dumbbell300,
    LucideIcons.clipboardList300,
    LucideIcons.terminal300,
    LucideIcons.palette300,
    LucideIcons.contrast300,
    LucideIcons.music300,
    LucideIcons.flag300,
    LucideIcons.barChart300,
    LucideIcons.coffee300,
    LucideIcons.dollarSign300,
    LucideIcons.heart300,
    LucideIcons.leaf300,
    LucideIcons.gamepad2300,
    LucideIcons.bike300,
    LucideIcons.car300,
    LucideIcons.plane300,
  ];

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0d0d0d),
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF0d0d0d),
      primary: purple,
      secondary: purpleDark,
    ),
    cardColor: const Color(0xFF1a1a1a),
    dividerColor: const Color(0xFF2a2a2a),
    fontFamily: 'SF Pro Display',
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0d0d0d),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: Color(0xFFaaaaaa)),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Color(0xFFaaaaaa)),
      bodySmall: TextStyle(color: Color(0xFF666666)),
    ),
  );

  static ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    colorScheme: const ColorScheme.light(
      surface: Color(0xFFF5F5F5),
      primary: purple,
      secondary: purpleDark,
    ),
    cardColor: Colors.white,
    dividerColor: const Color(0xFFE0E0E0),
    fontFamily: 'SF Pro Display',
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F5F5),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: Color(0xFF666666)),
    ),
  );
}
