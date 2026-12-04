import 'package:flutter/material.dart';

/// Brand palette. Deep stage-black surfaces with a sunset-to-aurora accent
/// family: coral, magenta, violet, blue and mint. A little Spotify depth,
/// a little Instagram colour, a little YouTube confidence.
class Brand {
  static const coral = Color(0xFFFF5F6D);
  static const rose = Color(0xFFFF2E93);
  static const violet = Color(0xFF9B6BFF);
  static const indigo = Color(0xFF5B7CFF);
  static const teal = Color(0xFF16D9C0);
  static const amber = Color(0xFFFFB020);
  static const mint = Color(0xFF9AF5E0);
  static const lime = Color(0xFFB7F34A);

  static const gradientWarm = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A5C), Color(0xFFFF2E93)],
  );

  static const gradientCool = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9B6BFF), Color(0xFF5B7CFF)],
  );

  static const gradientFresh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF16D9C0), Color(0xFF5B7CFF)],
  );

  /// Signature BhashaBridge gradient: sunset coral into electric violet.
  static const gradientAurora = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF3E8A), Color(0xFF9B6BFF), Color(0xFF5B7CFF)],
  );

  static const gradientStory = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFB020), Color(0xFFFF2E93), Color(0xFF9B6BFF)],
  );

  static const gradientNight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF151021), Color(0xFF07070B)],
  );

  static const avatarGradients = <List<Color>>[
    [Color(0xFFFF9A62), Color(0xFFFF2E93)],
    [Color(0xFF9B6BFF), Color(0xFF5B7CFF)],
    [Color(0xFF16D9C0), Color(0xFF3F8CFF)],
    [Color(0xFFFFC144), Color(0xFFFF5F6D)],
    [Color(0xFFB7F34A), Color(0xFF16D9C0)],
    [Color(0xFFFF6FA5), Color(0xFFB45CFF)],
    [Color(0xFF53E0FF), Color(0xFF5B7CFF)],
  ];

  /// Rich cover-art gradients for cards that don't have photos yet.
  static const coverGradients = <List<Color>>[
    [Color(0xFFFF6B6B), Color(0xFFFF2E93)],
    [Color(0xFF9B6BFF), Color(0xFF5B7CFF)],
    [Color(0xFF16D9C0), Color(0xFF2E7BFF)],
    [Color(0xFFFFB020), Color(0xFFFF5F6D)],
    [Color(0xFFB7F34A), Color(0xFF16D9C0)],
    [Color(0xFF53E0FF), Color(0xFF9B6BFF)],
  ];

  static List<Color> avatarGradient(String seed) {
    final h = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return avatarGradients[h % avatarGradients.length];
  }

  static List<Color> coverGradient(String seed) {
    final h = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return coverGradients[h % coverGradients.length];
  }
}

@immutable
class Palette {
  const Palette({
    required this.brightness,
    required this.bg,
    required this.bgAlt,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.accent,
    required this.heroGradient,
    required this.cardShadow,
  });

  final Brightness brightness;
  final Color bg;
  final Color bgAlt;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color line;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color accent;
  final LinearGradient heroGradient;
  final List<BoxShadow> cardShadow;

  bool get isDark => brightness == Brightness.dark;

  static const light = Palette(
    brightness: Brightness.light,
    bg: Color(0xFFFCFAFE),
    bgAlt: Color(0xFFF1ECFA),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF4F0FB),
    ink: Color(0xFF14101C),
    muted: Color(0xFF6E677C),
    line: Color(0x14000000),
    primary: Color(0xFFFF2E73),
    onPrimary: Colors.white,
    secondary: Brand.violet,
    accent: Brand.teal,
    heroGradient: Brand.gradientAurora,
    cardShadow: [
      BoxShadow(
        color: Color(0x140E0B14),
        blurRadius: 26,
        offset: Offset(0, 12),
      ),
      BoxShadow(
        color: Color(0x0AFF2E93),
        blurRadius: 44,
        offset: Offset(0, 18),
      ),
    ],
  );

  static const dark = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF07070B),
    bgAlt: Color(0xFF100C19),
    surface: Color(0xFF14101E),
    surfaceAlt: Color(0xFF1E1830),
    ink: Color(0xFFFAF7FF),
    muted: Color(0xFFA79FB8),
    line: Color(0x1FFFFFFF),
    primary: Color(0xFFFF5F6D),
    onPrimary: Colors.white,
    secondary: Color(0xFFB18CFF),
    accent: Color(0xFF16D9C0),
    heroGradient: Brand.gradientAurora,
    cardShadow: [
      BoxShadow(
        color: Color(0x99000000),
        blurRadius: 34,
        offset: Offset(0, 16),
      ),
      BoxShadow(
        color: Color(0x1AFF2E93),
        blurRadius: 48,
        offset: Offset(0, 18),
      ),
    ],
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  static ThemeData build(Palette p) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: Brand.rose,
          brightness: p.brightness,
        ).copyWith(
          primary: p.primary,
          onPrimary: p.onPrimary,
          secondary: p.secondary,
          surface: p.surface,
          onSurface: p.ink,
          outline: p.line,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(bodyColor: p.ink, displayColor: p.ink)
          .copyWith(
            displaySmall: base.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -1.8,
              height: 1.02,
            ),
            headlineLarge: base.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -1.4,
              height: 1.05,
            ),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -1.0,
              height: 1.1,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
            titleLarge: base.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.15,
            ),
            bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
            labelLarge: base.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
      iconTheme: IconThemeData(color: p.ink),
      dividerColor: p.line,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: p.ink,
          fontWeight: FontWeight.w900,
          fontSize: 22,
          letterSpacing: -0.7,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(color: p.bg, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
