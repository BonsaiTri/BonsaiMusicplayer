import 'package:flutter/material.dart';

/// Vietnamese Serenity palette — rice paddy & bonsai.
///
/// Every color used across the app comes from here so the design stays
/// coherent (and tunable in one place).
class AppPalette {
  const AppPalette._();

  /// Lush Paddy — primary green.
  static const Color lushPaddy = Color(0xFF6B8E23);

  /// Tender Sprout — fresh young-leaf green.
  static const Color tenderSprout = Color(0xFFA9C961);

  /// Warm Sunset — golden-orange accent.
  static const Color warmSunset = Color(0xFFF4A460);

  /// Misty Sky — pale morning haze.
  static const Color mistySky = Color(0xFFE0CFA0);

  /// Rich Earth — dark soil brown.
  static const Color richEarth = Color(0xFF5C4033);

  /// Bonsai Leaf — soft sage green.
  static const Color bonsaiLeaf = Color(0xFF8FBC8F);

  /// Rock & Shadow — cool slate.
  static const Color rockShadow = Color(0xFF708090);

  /// Bamboo Beige — warm tan.
  static const Color bambooBeige = Color(0xFFD2B48C);

  // Derived neutrals (tinted, never pure gray).
  static const Color ricePaper = Color(0xFFFAF6E9); // light background
  static const Color deepEarth = Color(0xFF211A14); // dark background
  static const Color darkSurface = Color(0xFF2B231B); // dark card surface
}

/// Typography: Playfair Display (serif) for headings, Be Vietnam Pro
/// (sans) for everything else. Both bundle full Vietnamese coverage.
class AppFonts {
  const AppFonts._();

  static const String heading = 'Playfair Display';
  static const String body = 'Be Vietnam Pro';
}

/// Material 3 design system in the Vietnamese Serenity palette.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    // Seed colors: paddy green by day, bonsai sage by night.
    final scheme = ColorScheme.fromSeed(
      seedColor: isLight ? AppPalette.lushPaddy : AppPalette.bonsaiLeaf,
      brightness: brightness,
    ).copyWith(
      // Hand-tuned accents from the palette.
      primary: isLight ? AppPalette.lushPaddy : AppPalette.tenderSprout,
      onPrimary: isLight ? Colors.white : AppPalette.deepEarth,
      secondary: AppPalette.warmSunset,
      tertiary: isLight ? AppPalette.richEarth : AppPalette.bambooBeige,
      surface: isLight ? AppPalette.ricePaper : AppPalette.darkSurface,
      onSurface: isLight ? AppPalette.richEarth : AppPalette.mistySky,
    );

    // Body text: Be Vietnam Pro everywhere; display & headline tiers get
    // the serif heading face.
    final base = (isLight ? Typography.material2021().black : Typography.material2021().white)
        .apply(fontFamily: AppFonts.body);
    final textTheme = base.copyWith(
      displayLarge: base.displayLarge?.copyWith(fontFamily: AppFonts.heading),
      displayMedium: base.displayMedium?.copyWith(fontFamily: AppFonts.heading),
      displaySmall: base.displaySmall?.copyWith(fontFamily: AppFonts.heading),
      headlineLarge: base.headlineLarge?.copyWith(fontFamily: AppFonts.heading),
      headlineMedium: base.headlineMedium?.copyWith(fontFamily: AppFonts.heading),
      headlineSmall: base.headlineSmall?.copyWith(fontFamily: AppFonts.heading),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor:
          isLight ? AppPalette.ricePaper : AppPalette.deepEarth,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: isLight ? AppPalette.ricePaper : AppPalette.deepEarth,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge
            ?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600),
      ),
      cardTheme: const CardThemeData(
        clipBehavior: Clip.antiAlias,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight ? Colors.white : AppPalette.darkSurface,
        indicatorColor:
            isLight ? AppPalette.tenderSprout.withValues(alpha: 0.35) : AppPalette.lushPaddy.withValues(alpha: 0.45),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? AppPalette.richEarth : AppPalette.bambooBeige,
        contentTextStyle: TextStyle(
          color: isLight ? AppPalette.ricePaper : AppPalette.deepEarth,
          fontFamily: AppFonts.body,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}