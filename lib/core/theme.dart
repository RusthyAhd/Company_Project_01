import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Signature TapOn luxury-meets-modern-marketplace design system.
/// Harmonizes the crisp white conversion clarity of high-density marketplaces
/// with the dark editorial sophistication of a private luxury boutique.
class TapOnColors {
  TapOnColors._();

  // Primary surfaces
  static const Color canvas = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1EFEA);
  static const Color champagneMist = Color(0xFFFBF5E9);

  // Obsidian / editorial dark
  static const Color obsidian = Color(0xFF101116);
  static const Color obsidianSoft = Color(0xFF1C1E26);
  static const Color slate = Color(0xFF2B2E38);

  // Luxury gold accents
  static const Color gold = Color(0xFFC8A050);
  static const Color goldLight = Color(0xFFE8CE8A);
  static const Color goldDeep = Color(0xFF9B762F);

  // Semantic & trust accents
  static const Color emerald = Color(0xFF0E6245);
  static const Color emeraldLight = Color(0xFFE7F4EE);
  static const Color crimson = Color(0xFFBA2632);
  static const Color crimsonLight = Color(0xFFFDECEF);
  static const Color amber = Color(0xFFD97706);

  // Typography & borders
  static const Color ink = Color(0xFF111216);
  static const Color inkSecondary = Color(0xFF5A5D66);
  static const Color inkMuted = Color(0xFF90939C);
  static const Color border = Color(0xFFE7E4DC);
  static const Color borderStrong = Color(0xFFD5D0C5);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE6C87D), Color(0xFFC8A050), Color(0xFF9E7730)],
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D202A), Color(0xFF101116), Color(0xFF090A0D)],
  );

  static const LinearGradient heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0x66000000), Color(0xE60B0C10)],
  );
}

class TapOnTheme {
  TapOnTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: TapOnColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: TapOnColors.obsidian,
        onPrimary: Colors.white,
        secondary: TapOnColors.gold,
        onSecondary: TapOnColors.obsidian,
        surface: TapOnColors.surface,
        onSurface: TapOnColors.ink,
        error: TapOnColors.crimson,
        onError: Colors.white,
      ),
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: TapOnColors.ink,
        letterSpacing: -0.5,
        height: 1.12,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: TapOnColors.ink,
        letterSpacing: -0.3,
        height: 1.18,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: TapOnColors.ink,
        letterSpacing: -0.2,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: TapOnColors.ink,
        letterSpacing: -0.2,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: TapOnColors.ink,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: TapOnColors.ink,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: TapOnColors.ink,
        height: 1.45,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: TapOnColors.inkSecondary,
        height: 1.4,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        color: TapOnColors.inkMuted,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: TapOnColors.surface,
        foregroundColor: TapOnColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: TapOnColors.ink,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TapOnColors.obsidian,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: TapOnColors.obsidian,
          side: const BorderSide(color: TapOnColors.borderStrong, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: TapOnColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: TapOnColors.obsidian,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: TapOnColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}

/// Editorial serif helper for bold luxury headlines.
TextStyle taponSerif({
  double size = 24,
  FontWeight weight = FontWeight.w700,
  Color color = TapOnColors.ink,
  double height = 1.15,
  double letterSpacing = -0.3,
}) {
  return GoogleFonts.playfairDisplay(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}
