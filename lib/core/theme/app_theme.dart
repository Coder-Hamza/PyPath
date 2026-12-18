import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../presentation/widgets/glass.dart';
import '../constants/app_colors.dart';

/// Central place for every color, gradient and text style used by PyPath.
class AppTheme {
  AppTheme._();

  static AppThemeVariant _variant = AppThemeVariant.dark;
  static AppPalette _palette = AppPalette.dark;

  static AppThemeVariant get variant => _variant;
  static AppPalette get palette => _palette;

  /// Switches the palette. The app root rebuilds every widget afterwards.
  static void applyVariant(AppThemeVariant v) {
    _variant = v;
    _palette = AppPalette.of(v);
  }

  // Theme-dependent palette
  static Color get background => _palette.background;
  static Color get backgroundBottom => _palette.backgroundBottom;
  static Color get surface => _palette.surface;
  static Color get card => _palette.card;
  static Color get cardBorder => _palette.cardBorder;
  static Color get codeBackground => _palette.codeBackground;

  // Fixed palette
  static const Color accent = AppColors.accent;
  static const Color secondary = AppColors.secondary;
  static const Color success = AppColors.success;
  static const Color error = AppColors.error;
  static const Color warning = AppColors.warning;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color textMuted = AppColors.textMuted;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [AppColors.success, AppColors.successGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Frosted glass: a brighter sheen in the top-left corner fading into the
  /// translucent card fill.
  static LinearGradient get cardGradient => LinearGradient(
    colors: [
      Color.alphaBlend(Colors.white.withValues(alpha: 0.07), card),
      card,
    ],
    stops: const [0, 0.65],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// The glass surface used by cards, tiles and panels.
  static BoxDecoration glassDecoration({
    double radius = 20,
    Color? tint,
    Color? borderColor,
  }) {
    final fill = tint == null
        ? card
        : Color.alphaBlend(tint.withValues(alpha: 0.12), card);
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        colors: [
          Color.alphaBlend(Colors.white.withValues(alpha: 0.07), fill),
          fill,
        ],
        stops: const [0, 0.65],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: borderColor ?? cardBorder, width: 1),
    );
  }

  /// Accent glow for highlighted elements.
  static List<BoxShadow> glow(Color color, {double strength = 0.35}) => [
    BoxShadow(
      color: color.withValues(alpha: strength),
      blurRadius: 22,
      spreadRadius: -4,
      offset: const Offset(0, 6),
    ),
  ];

  /// Monospace style for code blocks.
  static TextStyle codeStyle({double fontSize = 13}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        height: 1.55,
        color: AppColors.inlineCode,
      );

  static ThemeData get darkTheme {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    final textTheme = GoogleFonts.poppinsTextTheme(base.textTheme)
        .apply(bodyColor: textPrimary, displayColor: textPrimary);

    return base.copyWith(
      // Screens are transparent: the glass background is painted behind
      // every route (see the page transition builders below).
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: surface,
      colorScheme: ColorScheme.dark(
        primary: accent,
        onPrimary: background,
        secondary: secondary,
        onSecondary: textPrimary,
        surface: surface,
        onSurface: textPrimary,
        error: error,
        onError: textPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: textPrimary),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: accent.withValues(alpha: 0.22),
        side: BorderSide(color: cardBorder),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.poppins(color: textPrimary, fontSize: 13),
        checkmarkColor: accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accent, width: 1.6),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: cardBorder),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cardBorder),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
      ),
      listTileTheme: const ListTileThemeData(iconColor: textSecondary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: background,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: const BorderSide(color: accent, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.poppins(color: textPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: cardBorder),
        ),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        contentTextStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: textSecondary,
        ),
      ),
      dividerTheme: DividerThemeData(color: cardBorder, thickness: 1),
      // One smooth fade + slide for every screen on every platform; iOS
      // keeps the native transition so the swipe-back gesture still works.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: GlassCupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: GlassCupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: SmoothPageTransitionsBuilder(),
          TargetPlatform.fuchsia: SmoothPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Fade + short slide-in from the right, with the old page easing back.
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Each page carries its own glass background, so the page underneath
    // never shows through a transparent screen while it slides.
    child = GlassBackground(child: child);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(-0.06, 0),
      ).animate(outgoing),
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.6).animate(outgoing),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        ),
      ),
    );
  }
}

/// The native iOS transition (keeps swipe-back), with the glass background.
class GlassCupertinoPageTransitionsBuilder extends PageTransitionsBuilder {
  const GlassCupertinoPageTransitionsBuilder();

  static const _cupertino = CupertinoPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _cupertino.transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _cupertino.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    GlassBackground(child: child),
  );
}
