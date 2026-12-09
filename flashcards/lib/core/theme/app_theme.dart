
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  static const Color _mint = Color(0xFF75B99D);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final textTheme = GoogleFonts.nunitoTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );

    final scheme = ColorScheme.fromSeed(
      seedColor: _mint,
      brightness: brightness,
      primary: isDark ? const Color(0xFF91D3B5) : const Color(0xFF579B7C),
      secondary: const Color(0xFFB6DCC9),
      surface: isDark ? const Color(0xFF1C2923) : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,

      scaffoldBackgroundColor:
          isDark ? const Color(0xFF111B16) : const Color(0xFFF6FAF7),

      appBarTheme: AppBarTheme(
        backgroundColor:
            isDark ? const Color(0xFF111B16) : const Color(0xFFF6FAF7),
        foregroundColor:
            isDark ? const Color(0xFFEAF4ED) : const Color(0xFF263C30),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.paytoneOne(
          fontSize: 24,
          color: isDark ? const Color(0xFFEAF4ED) : const Color(0xFF263C30),
        ),
      ),

      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF1C2923) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isDark
                ? const Color(0xFF2B3B32)
                : const Color(0xFFE8F0EA),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1C2923) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF34483B)
                : const Color(0xFFE2ECE5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF34483B)
                : const Color(0xFFE2ECE5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _mint, width: 1.6),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark
              ? const Color(0xFF75B99D)
              : const Color(0xFF579B7C),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark
            ? const Color(0xFF75B99D)
            : const Color(0xFF579B7C),
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const CircleBorder(),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1C2923) : Colors.white,
        indicatorColor: isDark
            ? const Color(0xFF345444)
            : const Color(0xFFE2F1E8),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),

      dividerColor:
          isDark ? const Color(0xFF2B3B32) : const Color(0xFFE8F0EA),
    );
  }
}
