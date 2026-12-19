import 'package:material_ui/material_ui.dart';

class DriverColors {
  static const primary = Color(0xFF0C1D35);
  static const background = Color(0xFFF3F0EC);
  static const surface = Color(0xFFFCFCFC);
  static const accent = Color(0xFFD4E3F3);

  static const text = Color(0xFF0C1D35);
  static const secondaryText = Color(0xFF747981);
  static const border = Color(0xFFE4E3E0);

  // Crowd status
  static const available = Color(0xFF42B883);
  static const moderate = Color(0xFFEAB308);
  static const crowded = Color(0xFFC93648);

  static const warningBackground = Color(0xFFFFF2D5);

  // Map colours
  static const mapBackground = Color(0xFFE0EAF1);
  static const mapWater = Color(0xFFABD6E8);
  static const mapPark = Color(0xFFB9DCC8);
}

class DriverTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,

      fontFamily: 'GoogleSans',

      scaffoldBackgroundColor: DriverColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: DriverColors.primary,
        primary: DriverColors.primary,
        secondary: DriverColors.accent,
        surface: DriverColors.surface,
        onPrimary: Colors.white,
        onSurface: DriverColors.text,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: DriverColors.background,
        foregroundColor: DriverColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 65,
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: DriverColors.primary,
        ),

        headlineSmall: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: DriverColors.primary,
        ),

        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: DriverColors.primary,
        ),

        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: DriverColors.primary,
        ),

        bodyMedium: TextStyle(
          fontSize: 14,
          color: DriverColors.text,
        ),

        bodySmall: TextStyle(
          fontSize: 12,
          color: DriverColors.secondaryText,
        ),
      ),

      iconTheme: const IconThemeData(
        color: DriverColors.primary,
        size: 24,
      ),

      dividerTheme: const DividerThemeData(
        color: DriverColors.border,
        thickness: 1,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: DriverColors.surface,
        indicatorColor: DriverColors.accent,
        height: 70,
        elevation: 0,

        iconTheme: WidgetStateProperty.all(
          const IconThemeData(
            color: DriverColors.primary,
            size: 24,
          ),
        ),

        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: DriverColors.primary,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: DriverColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DriverColors.primary,

          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DriverColors.surface,

        contentPadding: const EdgeInsets.all(14),

        hintStyle: const TextStyle(
          color: DriverColors.secondaryText,
          fontSize: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),

          borderSide: const BorderSide(
            color: DriverColors.primary,
            width: 1.2,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: DriverColors.background,
        selectedColor: DriverColors.accent,

        side: const BorderSide(
          color: DriverColors.border,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),

        labelStyle: const TextStyle(
          color: DriverColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}