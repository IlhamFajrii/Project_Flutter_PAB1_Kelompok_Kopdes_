import 'package:flutter/material.dart';
import '../shared/transitions/page_transitions.dart';

class AppTheme {
  // Figma "Classique" Color Tokens
  static const Color obsidian = Color(0xFF211B1A);
  static const Color burgundy = Color(0xFF542D32);
  static const Color burgundyHover = Color(0xFF6B3940);
  static const Color gold = Color(0xFFC4A46A);
  static const Color goldLight = Color(0xFFE2C46E);
  static const Color ivory = Color(0xFFE9DFCC);
  static const Color cream = Color(0xFFF5F0E7);
  static const Color forest = Color(0xFF354238);
  static const Color taupe = Color(0xFF928476);
  static const Color paper = Color(0xFFFBF8F2);
  static const Color line = Color(0x2E542D32); // rgba(84, 45, 50, 0.18)

  // Typography Constants
  static const String serifFont = 'Georgia';

  static TextStyle serif({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return TextStyle(
      fontFamily: serifFont,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  static TextStyle eyebrow({Color color = burgundy}) {
    return TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      letterSpacing: 2.0,
      color: color,
    );
  }

  // Light Theme
  static final ThemeData lightTheme = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: cream,
      primaryColor: burgundy,
      colorScheme: const ColorScheme.light(
        primary: burgundy,
        onPrimary: Colors.white,
        primaryContainer: ivory,
        onPrimaryContainer: obsidian,
        secondary: gold,
        onSecondary: obsidian,
        secondaryContainer: Color(0xFFEFE6D5),
        onSecondaryContainer: obsidian,
        surface: paper,
        onSurface: obsidian,
        surfaceContainerHighest: ivory,
        outline: line,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: obsidian,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: serifFont,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: obsidian,
          letterSpacing: 1.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: const BorderSide(color: line, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cream,
        indicatorColor: burgundy.withAlpha(25),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: burgundy,
            );
          }
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: taupe,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: burgundy);
          }
          return const IconThemeData(color: taupe);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper.withAlpha(200),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        hintStyle: const TextStyle(
          color: taupe,
          fontSize: 13,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,
          minimumSize: const Size(88, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: const BorderSide(color: burgundy),
          ),
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: obsidian,
          minimumSize: const Size(88, 48),
          side: const BorderSide(color: line, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: burgundy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: line),
        ),
        labelStyle: const TextStyle(fontSize: 12, color: taupe),
        secondaryLabelStyle: const TextStyle(fontSize: 12, color: Colors.white),
      ),
      dividerTheme: const DividerThemeData(
        color: line,
        thickness: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PremiumPageTransitionsBuilder(),
          TargetPlatform.iOS: PremiumPageTransitionsBuilder(),
          TargetPlatform.windows: PremiumPageTransitionsBuilder(),
          TargetPlatform.linux: PremiumPageTransitionsBuilder(),
          TargetPlatform.macOS: PremiumPageTransitionsBuilder(),
        },
      ),
    );
  }

  // Dark Theme (Obsidian & Gold)
  static final ThemeData darkTheme = _buildDarkTheme();

  static ThemeData _buildDarkTheme() {
    const darkLine = Color(0x35C4A46A);
    const darkSurface = Color(0xFF282120);
    const darkCard = Color(0xFF2B2423);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidian,
      primaryColor: gold,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        onPrimary: obsidian,
        primaryContainer: Color(0xFF382F24),
        onPrimaryContainer: goldLight,
        secondary: burgundy,
        onSecondary: Colors.white,
        secondaryContainer: Color(0xFF3F2124),
        onSecondaryContainer: ivory,
        surface: darkCard,
        onSurface: cream,
        surfaceContainerHighest: darkSurface,
        outline: darkLine,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: obsidian,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: serifFont,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: cream,
          letterSpacing: 1.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: const BorderSide(color: darkLine, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: obsidian,
        indicatorColor: gold.withAlpha(35),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: gold,
            );
          }
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: taupe,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: gold);
          }
          return const IconThemeData(color: taupe);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: darkLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: darkLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        hintStyle: const TextStyle(
          color: taupe,
          fontSize: 13,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: obsidian,
          minimumSize: const Size(88, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: const BorderSide(color: gold),
          ),
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cream,
          minimumSize: const Size(88, 48),
          side: const BorderSide(color: darkLine, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: gold,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: darkLine),
        ),
        labelStyle: const TextStyle(fontSize: 12, color: taupe),
        secondaryLabelStyle: const TextStyle(fontSize: 12, color: obsidian),
      ),
      dividerTheme: const DividerThemeData(
        color: darkLine,
        thickness: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PremiumPageTransitionsBuilder(),
          TargetPlatform.iOS: PremiumPageTransitionsBuilder(),
          TargetPlatform.windows: PremiumPageTransitionsBuilder(),
          TargetPlatform.linux: PremiumPageTransitionsBuilder(),
          TargetPlatform.macOS: PremiumPageTransitionsBuilder(),
        },
      ),
    );
  }
}
