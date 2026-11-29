import 'package:flutter/material.dart';

/// Representation of a selectable user accent color option.
class AccentOption {
  final String key;
  final String label;
  final Color? color;

  const AccentOption({
    required this.key,
    required this.label,
    this.color,
  });

  bool get isDynamic => color == null;
}

/// Curated Material 3 Expressive accent color presets.
class AppAccents {
  static const String dynamicKey = 'dynamic';

  static const List<AccentOption> options = [
    AccentOption(key: 'dynamic', label: 'Dynamic'),
    AccentOption(key: 'violet', label: 'Violet', color: Color(0xFF6750A4)),
    AccentOption(key: 'blue', label: 'Ocean', color: Color(0xFF0061A4)),
    AccentOption(key: 'teal', label: 'Teal', color: Color(0xFF006A6A)),
    AccentOption(key: 'green', label: 'Forest', color: Color(0xFF2E6C38)),
    AccentOption(key: 'amber', label: 'Amber', color: Color(0xFF8C5000)),
    AccentOption(key: 'coral', label: 'Crimson', color: Color(0xFFB3261E)),
    AccentOption(key: 'pink', label: 'Sakura', color: Color(0xFF9B4062)),
  ];

  static AccentOption fromKey(String key) {
    return options.firstWhere(
      (opt) => opt.key == key,
      orElse: () => options.first,
    );
  }
}

/// Material 3 Expressive theme definitions for Resonance.
class AppTheme {
  const AppTheme._();

  /// Default seed color when no wallpaper or artwork palette is available.
  static const Color defaultSeed = Color(0xFF6750A4); // Expressive Violet

  /// Builds the light [ThemeData] from a [ColorScheme] or seed color.
  static ThemeData lightTheme({ColorScheme? colorScheme, Color? seedColor}) {
    final base = colorScheme ??
        ColorScheme.fromSeed(
          seedColor: seedColor ?? defaultSeed,
          brightness: Brightness.light,
        );

    // Optimized pure white mode surfaces with crisp contrast
    final optimizedScheme = base.copyWith(
      surface: const Color(0xFFFFFFFF),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF7F6FB),
      surfaceContainer: const Color(0xFFF1EFF6),
      surfaceContainerHigh: const Color(0xFFEBE8F1),
      surfaceContainerHighest: const Color(0xFFE4E1EA),
      onSurface: const Color(0xFF19181D),
      onSurfaceVariant: const Color(0xFF48454E),
    );

    return _buildTheme(optimizedScheme, Brightness.light);
  }

  /// Builds the dark [ThemeData] from a [ColorScheme] or seed color.
  static ThemeData darkTheme({
    ColorScheme? colorScheme,
    Color? seedColor,
    bool isAmoled = false,
  }) {
    final base = colorScheme ??
        ColorScheme.fromSeed(
          seedColor: seedColor ?? defaultSeed,
          brightness: Brightness.dark,
        );

    // Optimized deep midnight obsidian dark mode surfaces (or AMOLED pure black)
    final optimizedScheme = base.copyWith(
      surface: isAmoled ? const Color(0xFF000000) : const Color(0xFF121118),
      surfaceContainerLowest: isAmoled ? const Color(0xFF000000) : const Color(0xFF0A090E),
      surfaceContainerLow: isAmoled ? const Color(0xFF0D0D0D) : const Color(0xFF18161E),
      surfaceContainer: isAmoled ? const Color(0xFF161616) : const Color(0xFF1F1C25),
      surfaceContainerHigh: isAmoled ? const Color(0xFF222222) : const Color(0xFF2A2731),
      surfaceContainerHighest: isAmoled ? const Color(0xFF2C2C2C) : const Color(0xFF35323C),
      onSurface: const Color(0xFFF4F0F8),
      onSurfaceVariant: const Color(0xFFCAC4D0),
    );

    return _buildTheme(optimizedScheme, Brightness.dark);
  }

  static ThemeData _buildTheme(ColorScheme scheme, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: scheme.onSurface,
        ),
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.05,
          color: scheme.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.15,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.25,
          color: scheme.onSurface,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
          color: scheme.onSurfaceVariant,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: scheme.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        modalBackgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        iconColor: scheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
    );
  }
}
