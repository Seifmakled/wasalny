import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Wasalny design tokens — near-monochrome system with warm map tones.
abstract final class W {
  // Ink scale
  static const Color black = Color(0xFF000000);
  static const Color ink = Color(0xFF141414);
  static const Color gray900 = Color(0xFF212121);
  static const Color gray700 = Color(0xFF4F4F4F);
  static const Color gray500 = Color(0xFF6F6F6F);
  static const Color gray400 = Color(0xFF9E9E9E);
  static const Color gray300 = Color(0xFFD9D9D9);
  static const Color gray200 = Color(0xFFEAEAEA);
  static const Color gray100 = Color(0xFFF3F3F3);
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic accents
  static const Color green = Color(0xFF0E8345);
  static const Color blue = Color(0xFF276EF1);
  static const Color red = Color(0xFFDE1135);
  static const Color gold = Color(0xFF8A6D00);
  static const Color goldBg = Color(0xFFFFF3C2);

  // Map palette
  static const Color mapBg = Color(0xFFECE9E1);
  static const Color mapRoad = Color(0xFFFFFFFF);
  static const Color mapAvenue = Color(0xFFF6E7C4);
  static const Color mapPark = Color(0xFFCBE5C0);
  static const Color mapWater = Color(0xFFB9D9EE);
  static const Color mapBlock = Color(0xFFE3DFD5);

  // Radii
  static const double rSm = 8;
  static const double rMd = 12;
  static const double rLg = 16;

  static List<BoxShadow> get floatShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.14),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];
}

ThemeData buildWasalnyTheme() {
  final scheme = const ColorScheme.light(
    primary: W.black,
    onPrimary: W.white,
    secondary: W.gray900,
    onSecondary: W.white,
    surface: W.white,
    onSurface: W.ink,
    error: W.red,
    onError: W.white,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
    bodyColor: W.ink,
    displayColor: W.ink,
  );

  return base.copyWith(
    scaffoldBackgroundColor: W.white,
    splashFactory: InkSparkle.splashFactory,
    textTheme: text.copyWith(
      displaySmall: text.displaySmall!
          .copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2),
      headlineMedium: text.headlineMedium!
          .copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
      headlineSmall: text.headlineSmall!
          .copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
      titleLarge: text.titleLarge!
          .copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: text.titleMedium!
          .copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
      bodyMedium: text.bodyMedium!.copyWith(height: 1.45),
      bodySmall: text.bodySmall!.copyWith(color: W.gray500, height: 1.4),
      labelLarge: text.labelLarge!.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: W.white,
      foregroundColor: W.ink,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(color: W.gray200, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: W.black,
        foregroundColor: W.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(W.rSm)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: W.white,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
