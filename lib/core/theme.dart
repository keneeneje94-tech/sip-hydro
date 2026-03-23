import 'package:flutter/material.dart';

class AppTheme {
  // --- PREMIUM COLOR PALETTE (VIBRANT DARK MODE) ---
  static const Color background = Color(0xFF0F172A); // Deep slate
  static const Color surface = Color(0xFF1E293B);    // Slate
  static const Color primaryText = Color(0xFFF8FAFC);
  static const Color secondaryText = Color(0xFF94A3B8);
  
  static const Color waterBlue = Color(0xFF38BDF8);   // Vibrant Sky Blue
  static const Color waterAccent = Color(0xFF0EA5E9); // Deep Sky Blue
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);

  // --- GRADIENTS ---
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [waterBlue, waterAccent],
  );

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  
  // Adding lightTheme as a copy of dark for now to satisfy initial build, or we can make it actually light
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    bool isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? background : Colors.white,
      primaryColor: waterBlue,
      colorScheme: isDark 
        ? ColorScheme.dark(
            primary: waterBlue,
            secondary: waterAccent,
            surface: surface,
            onSurface: primaryText,
            background: background,
            onBackground: primaryText,
          )
        : ColorScheme.light(
            primary: waterBlue,
            secondary: waterAccent,
            surface: Colors.white,
            onSurface: const Color(0xFF1A1C1E),
            background: const Color(0xFFF8F9FF),
            onBackground: const Color(0xFF1A1C1E),
          ),
      fontFamily: 'Outfit',
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: isDark ? primaryText : const Color(0xFF1A1C1E)),
        titleTextStyle: TextStyle(
          color: isDark ? primaryText : const Color(0xFF1A1C1E),
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? surface : Colors.white,
        elevation: isDark ? 8 : 2,
        shadowColor: isDark ? Colors.black45 : Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: waterBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }
}
