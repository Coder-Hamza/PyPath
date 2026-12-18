import 'package:flutter/painting.dart';

/// The app's colour themes (Settings → Theme).
enum AppThemeVariant {
  dark('Midnight Glass', 'Graphite glass with Python-blue light'),
  amoled('AMOLED Black', 'Pure black glass, saves battery on OLED'),
  darkBlue('Ocean Glass', 'Deep sea blue with teal light');

  final String label;
  final String description;
  const AppThemeVariant(this.label, this.description);

  static AppThemeVariant fromName(String? name) => values.firstWhere(
    (v) => v.name == name,
    orElse: () => AppThemeVariant.dark,
  );
}

/// Background-type colours that change with the theme variant.
///
/// PyPath "glass" design: every screen sits on a two-tone gradient with a
/// faint terminal dot grid and three soft light orbs ([orbA], [orbB],
/// [orbC]); cards are translucent frosted glass ([card] / [cardBorder]) so
/// that light shows through. [surface] stays opaque for dialogs, sheets and
/// menus, which float above the glass.
class AppPalette {
  /// Top of the screen gradient (also the system navigation bar colour).
  final Color background;

  /// Bottom of the screen gradient.
  final Color backgroundBottom;
  final Color surface;

  /// Translucent glass fill.
  final Color card;

  /// Glass edge highlight.
  final Color cardBorder;
  final Color codeBackground;

  /// Dot-grid colour.
  final Color grid;

  /// Light orbs: top right, bottom left, centre.
  final Color orbA;
  final Color orbB;
  final Color orbC;

  const AppPalette({
    required this.background,
    required this.backgroundBottom,
    required this.surface,
    required this.card,
    required this.cardBorder,
    required this.codeBackground,
    required this.grid,
    required this.orbA,
    required this.orbB,
    required this.orbC,
  });

  /// "Midnight Glass": graphite-navy with Python-blue and cyan light.
  static const dark = AppPalette(
    background: Color(0xFF090B12),
    backgroundBottom: Color(0xFF151A27),
    surface: Color(0xFF171C2A),
    card: Color(0x14FFFFFF), // white 8%
    cardBorder: Color(0x26FFFFFF), // white 15%
    codeBackground: Color(0xE6080A10),
    grid: Color(0x14FFFFFF),
    orbA: Color(0xFF3776AB), // Python blue
    orbB: Color(0xFF7C4DFF), // violet
    orbC: Color(0xFF00D4FF), // cyan
  );

  /// "AMOLED Black": pure black, glass only where there is content.
  static const amoled = AppPalette(
    background: Color(0xFF000000),
    backgroundBottom: Color(0xFF07070B),
    surface: Color(0xFF101016),
    card: Color(0x0FFFFFFF), // white 6%
    cardBorder: Color(0x21FFFFFF),
    codeBackground: Color(0xF0050507),
    grid: Color(0x0DFFFFFF),
    orbA: Color(0xFF2B5B84),
    orbB: Color(0xFF4A2F99),
    orbC: Color(0xFF007A94),
  );

  /// "Ocean Glass": deep sea blue with teal light.
  static const darkBlue = AppPalette(
    background: Color(0xFF051326),
    backgroundBottom: Color(0xFF0D2A48),
    surface: Color(0xFF0F2742),
    card: Color(0x17FFFFFF), // white 9%
    cardBorder: Color(0x29FFFFFF),
    codeBackground: Color(0xE6041020),
    grid: Color(0x14FFFFFF),
    orbA: Color(0xFF00D4FF),
    orbB: Color(0xFF00BFA5),
    orbC: Color(0xFF3776AB),
  );

  static AppPalette of(AppThemeVariant v) => switch (v) {
    AppThemeVariant.dark => dark,
    AppThemeVariant.amoled => amoled,
    AppThemeVariant.darkBlue => darkBlue,
  };
}

/// Every fixed colour used by PyPath. Theme-dependent background colours
/// live in [AppPalette]; `AppTheme` exposes both.
class AppColors {
  AppColors._();

  // Brand & status
  static const Color accent = Color(0xFF00D4FF); // cyan / blue
  static const Color secondary = Color(0xFF7C4DFF); // purple
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF5370);
  static const Color warning = Color(0xFFFFC857);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AA3C7);
  static const Color textMuted = Color(0xFF5E6790);
  static const Color successGradientEnd = Color(0xFF00B8D4);
  static const Color inlineCode = Color(0xFFD6DEFF);

  // Screens & widgets

  /// Easter egg card
  static const Color pakistanGreen = Color(0xFF01411C);
  static const Color pakistanGreenLight = Color(0xFF0B5D2A);
  static const Color mint = Color(0xFFB9F6CA);

  /// Dark navy (also the default background)
  static const Color navy = Color(0xFF0A0E21);

  /// Progress card gradient
  static const Color progressCardMid = Color(0xFF1B1F5C);
  static const Color progressCardEnd = Color(0xFF3A1C8C);

  /// Certificate background gradient
  static const Color certificateStart = Color(0xFF0B1030);
  static const Color certificateMid = Color(0xFF141A4A);
  static const Color certificateEnd = Color(0xFF2A1366);
  static const Color splashGlow = Color(0xFF16204A);
  static const Color offlineBannerText = Color(0xFF1A1300);

  /// Code block "window" dots
  static const Color windowDotRed = Color(0xFFFF5F57);
  static const Color windowDotYellow = Color(0xFFFEBC2E);
  static const Color windowDotGreen = Color(0xFF28C840);

  /// Snake logo
  static const Color pythonBlue = Color(0xFF3776AB);
  static const Color pythonBlueDark = Color(0xFF2B5B84);
  static const Color pythonYellow = Color(0xFFFFD43B);

  /// Lesson body text
  static const Color bodyText = Color(0xFFD5DAF0);
  static const Color chatText = Color(0xFFDDE2F5);
  static const Color artSkin = Color(0xFFF3D9B1);

  /// Streak flame
  static const Color flameOrange = Color(0xFFFF6D00);
  static const Color flameRed = Color(0xFFFF1744);
  static const Color flameAmber = Color(0xFFFFB300);

  /// Challenge banner
  static const Color challengeOrange = Color(0xFFFF8F00);
  static const Color challengePink = Color(0xFFFF4081);

  /// Confetti
  static const Color confettiPink = Color(0xFFFF6B9D);
  static const Color confettiAmber = Color(0xFFFFC107);
  static const Color gold = Color(0xFFFFC94D);
  static const Color sparkYellow = Color(0xFFFFD54F);
}
