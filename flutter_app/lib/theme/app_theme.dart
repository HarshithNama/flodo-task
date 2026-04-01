import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Brand Palette ────────────────────────────────────────────────────────────

const kBgDark       = Color(0xFF0D0D1A);
const kBgCard       = Color(0xFF161628);
const kBgCardLight  = Color(0xFF1E1E36);
const kSurface      = Color(0xFF1A1A30);
const kBorder       = Color(0xFF2A2A45);
const kBorderLight  = Color(0xFF3A3A58);
const kTextPrimary  = Color(0xFFF0F0F5);
const kTextSecondary = Color(0xFF9898B0);
const kTextMuted    = Color(0xFF6B6B88);

// Vibrant accent gradients
const kAccentIndigo = Color(0xFF6C63FF);
const kAccentPurple = Color(0xFFB24BF3);
const kAccentCyan   = Color(0xFF00D4AA);
const kAccentPink   = Color(0xFFFF6B9D);
const kAccentOrange = Color(0xFFFF8A50);
const kAccentBlue   = Color(0xFF4DA0FF);

const kGradientPrimary = LinearGradient(
  colors: [kAccentIndigo, kAccentPurple],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kGradientCyan = LinearGradient(
  colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kGradientWarm = LinearGradient(
  colors: [kAccentOrange, kAccentPink],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kGradientAppBar = LinearGradient(
  colors: [Color(0xFF0D0D1A), Color(0xFF1A1035)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// ── Status Colours (vibrant) ─────────────────────────────────────────────────

const statusColors = <String, Color>{
  'To-Do':       Color(0xFF8B8FA3),
  'In Progress': Color(0xFFFFB020),
  'Done':        Color(0xFF00E68A),
};

const statusGlowColors = <String, Color>{
  'To-Do':       Color(0x408B8FA3),
  'In Progress': Color(0x40FFB020),
  'Done':        Color(0x4000E68A),
};

const statusIcons = <String, IconData>{
  'To-Do':       Icons.radio_button_unchecked_rounded,
  'In Progress': Icons.timelapse_rounded,
  'Done':        Icons.check_circle_rounded,
};

const statusGradients = <String, LinearGradient>{
  'To-Do': LinearGradient(colors: [Color(0xFF8B8FA3), Color(0xFF6B6F83)]),
  'In Progress': LinearGradient(colors: [Color(0xFFFFB020), Color(0xFFFF8A50)]),
  'Done': LinearGradient(colors: [Color(0xFF00E68A), Color(0xFF00B4D8)]),
};

// ── Theme ────────────────────────────────────────────────────────────────────

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: kBgDark,
  colorScheme: ColorScheme.dark(
    surface: kBgDark,
    primary: kAccentIndigo,
    secondary: kAccentPurple,
    tertiary: kAccentCyan,
    onSurface: kTextPrimary,
    onPrimary: Colors.white,
    outline: kBorder,
  ),
  textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
    headlineLarge: GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      color: kTextPrimary,
      letterSpacing: -0.5,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: kTextPrimary,
      letterSpacing: -0.3,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: kTextPrimary,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: kTextPrimary,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: kTextSecondary,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: kTextSecondary,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: kTextMuted,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: kTextMuted,
      letterSpacing: 0.8,
    ),
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    color: kBgCard,
    surfaceTintColor: Colors.transparent,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: kBgCardLight,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: kBorder, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: kBorder, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: kAccentIndigo, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    hintStyle: GoogleFonts.inter(color: kTextMuted, fontSize: 14),
    labelStyle: GoogleFonts.inter(color: kTextSecondary, fontSize: 14),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
      textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
      backgroundColor: kAccentIndigo,
    ),
  ),
  appBarTheme: AppBarTheme(
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.transparent,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      color: kTextPrimary,
    ),
    iconTheme: const IconThemeData(color: kTextPrimary),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: kBgCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: kTextPrimary,
    ),
    contentTextStyle: GoogleFonts.inter(
      fontSize: 14,
      color: kTextSecondary,
    ),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: kBgCard,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: kBgCardLight,
    contentTextStyle: GoogleFonts.inter(color: kTextPrimary, fontSize: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    behavior: SnackBarBehavior.floating,
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: kBgCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    textStyle: GoogleFonts.inter(color: kTextPrimary, fontSize: 14),
  ),
  dropdownMenuTheme: DropdownMenuThemeData(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kBgCardLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: kBorder),
      ),
    ),
  ),
);

// ── Helpers ──────────────────────────────────────────────────────────────────

/// Glassmorphic container decoration
BoxDecoration glassDecoration({
  Color? color,
  double opacity = 0.06,
  double borderOpacity = 0.1,
  double radius = 20,
}) {
  return BoxDecoration(
    color: (color ?? Colors.white).withOpacity(opacity),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: (color ?? Colors.white).withOpacity(borderOpacity),
      width: 1,
    ),
  );
}

/// Gradient box decoration
BoxDecoration gradientDecoration({
  required LinearGradient gradient,
  double radius = 14,
}) {
  return BoxDecoration(
    gradient: gradient,
    borderRadius: BorderRadius.circular(radius),
  );
}
