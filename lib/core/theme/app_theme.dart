import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core Palette ──────────────────────────────────────────────────────────
  // Deep medical-tech aesthetic: near-black navy + electric teal + neon emerald
  static const Color bg           = Color(0xFF050C18);   // Deep space navy
  static const Color bgCard       = Color(0xFF0C1829);   // Card navy
  static const Color bgElevated   = Color(0xFF101F35);   // Elevated surfaces
  static const Color bgGlass      = Color(0xFF132039);   // Glass layers

  static const Color primary      = Color(0xFF00D4AA);   // Electric teal (main)
  static const Color primaryDark  = Color(0xFF00A884);   // Teal hover state
  static const Color secondary    = Color(0xFF3B82F6);   // Electric blue (accent)
  static const Color accent       = Color(0xFF10F4A8);   // Neon mint (highlight)
  static const Color danger       = Color(0xFFFF4757);   // Vivid red
  static const Color warning      = Color(0xFFFFBE21);   // Amber
  static const Color success      = Color(0xFF00D4AA);   // Same as primary (teal)
  static const Color purple       = Color(0xFF8B5CF6);   // Violet for dispenser

  static const Color textPrimary  = Color(0xFFF0F6FF);
  static const Color textSecondary = Color(0xFF7A9CC0);
  static const Color textMuted    = Color(0xFF3D5A7A);
  static const Color border       = Color(0xFF152133);
  static const Color borderLight  = Color(0xFF1E3352);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D4AA), Color(0xFF0099FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dispenserGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFFF4757), Color(0xFFFF8A00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF050C18), Color(0xFF0A1628)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Typography ────────────────────────────────────────────────────────────
  static TextStyle get display => GoogleFonts.syne(
    fontSize: 38, fontWeight: FontWeight.w800,
    color: textPrimary, height: 1.1, letterSpacing: -1.0,
  );

  static TextStyle get headingLarge => GoogleFonts.syne(
    fontSize: 26, fontWeight: FontWeight.w700,
    color: textPrimary, letterSpacing: -0.5,
  );

  static TextStyle get headingMedium => GoogleFonts.syne(
    fontSize: 20, fontWeight: FontWeight.w700,
    color: textPrimary, letterSpacing: -0.3,
  );

  static TextStyle get headingSmall => GoogleFonts.syne(
    fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary,
  );

  static TextStyle get body => GoogleFonts.dmSans(
    fontSize: 15, fontWeight: FontWeight.w400,
    color: textPrimary, height: 1.65,
  );

  static TextStyle get bodySmall => GoogleFonts.dmSans(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: textSecondary, height: 1.5,
  );

  static TextStyle get label => GoogleFonts.dmSans(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: textSecondary, letterSpacing: 0.5,
  );

  static TextStyle get labelLarge => GoogleFonts.dmSans(
    fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary,
  );

  static TextStyle get mono => GoogleFonts.jetBrainsMono(
    fontSize: 13, fontWeight: FontWeight.w500, color: primary,
  );

  // ── Theme Data ─────────────────────────────────────────────────────────────
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: bgCard,
        error: danger,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: display,
        headlineLarge: headingLarge,
        headlineMedium: headingMedium,
        titleLarge: headingSmall,
        bodyLarge: body,
        bodyMedium: bodySmall,
        labelLarge: labelLarge,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        titleTextStyle: headingSmall,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: labelLarge.copyWith(color: Colors.black, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: danger),
        ),
        labelStyle: label,
        hintStyle: bodySmall,
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: bgElevated,
        selectedColor: primary.withOpacity(0.15),
        side: const BorderSide(color: border),
        labelStyle: bodySmall.copyWith(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgCard,
        indicatorColor: primary.withOpacity(0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primary, size: 24);
          }
          return const IconThemeData(color: textMuted, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return label.copyWith(color: primary, fontSize: 11);
          }
          return label.copyWith(color: textMuted, fontSize: 11);
        }),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgGlass,
        contentTextStyle: body.copyWith(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.black : textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : bgElevated,
        ),
      ),
    );
  }
}
