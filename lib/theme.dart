import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const bg = Color(0xFF080810);
  static const surface = Color(0xFF0F0F1A);
  static const card = Color(0xFF151523);
  static const cardElevated = Color(0xFF1C1C2E);
  static const border = Color(0xFF252538);
  static const borderSubtle = Color(0xFF1A1A2E);

  static const accent = Color(0xFF7B6EF6);
  static const accentBright = Color(0xFF9B8FFF);
  static const accentAlt = Color(0xFF00C9E8);
  static const accentWarm = Color(0xFFE879F9);

  static const textPrimary = Color(0xFFF2F2FF);
  static const textSecondary = Color(0xFF9090B8);
  static const textMuted = Color(0xFF454568);
  static const textDisabled = Color(0xFF2A2A45);

  static const success = Color(0xFF4ADE80);
  static const error = Color(0xFFFF6B6B);

  static final accentGradient = LinearGradient(
    colors: [accent, accentAlt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static final warmGradient = LinearGradient(
    colors: [accentWarm, accent, accentAlt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get theme {
    final base = ThemeData.dark();
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentAlt,
        surface: surface,
        background: bg,
        error: error,
      ),
      textTheme: GoogleFonts.outfitTextTheme(base.textTheme).copyWith(
        bodyMedium: GoogleFonts.inter(color: textPrimary),
        bodySmall: GoogleFonts.inter(color: textSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      iconTheme: const IconThemeData(color: textSecondary),
      dividerColor: border,
      listTileTheme: const ListTileThemeData(iconColor: textSecondary),
      popupMenuTheme: PopupMenuThemeData(
        color: cardElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 8,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}