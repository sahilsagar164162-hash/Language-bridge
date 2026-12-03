import 'package:flutter/material.dart';

/// Brand palette. Warm coral + violet + teal: playful but calm.
class Brand {
  static const coral = Color(0xFFFF5A5F);
  static const rose = Color(0xFFFF3E8A);
  static const violet = Color(0xFF7C5CFF);
  static const indigo = Color(0xFF4A6BFF);
  static const teal = Color(0xFF10B5A5);
  static const amber = Color(0xFFFFB020);
  static const mint = Color(0xFFB8F2E6);

  static const gradientWarm = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7A5C), Color(0xFFFF3E8A)],
  );
  static const gradientCool = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B6BFF), Color(0xFF4A6BFF)],
  );
  static const gradientFresh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF19C9B4), Color(0xFF3F8CFF)],
  );

  static const avatarGradients = <List<Color>>[
    [Color(0xFFFF8A65), Color(0xFFFF4D8D)],
    [Color(0xFF8B6BFF), Color(0xFF4A6BFF)],
    [Color(0xFF16C7B3), Color(0xFF3F8CFF)],
    [Color(0xFFFFB020), Color(0xFFFF6B4A)],
    [Color(0xFF66D17A), Color(0xFF10B5A5)],
    [Color(0xFFFF6FA5), Color(0xFFB45CFF)],
  ];

  static List<Color> avatarGradient(String seed) {
    final h = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return avatarGradients[h % avatarGradients.length];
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
    bg: Color(0xFFFFF8F4),
    bgAlt: Color(0xFFFFEFE9),
    surface: Colors.white,
    surfaceAlt: Color(0xFFFFF3EE),
    ink: Color(0xFF241F33),
    muted: Color(0xFF7A7288),
    line: Color(0x14000000),
    primary: Brand.coral,
    onPrimary: Colors.white,
    secondary: Brand.violet,
    accent: Brand.teal,
    heroGradient: Brand.gradientWarm,
    cardShadow: [
      BoxShadow(color: Color(0x140E0B14), blurRadius: 28, offset: Offset(0, 12)),
    ],
  );

  static const dark = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF0E0B14),
    bgAlt: Color(0xFF151020),
    surface: Color(0xFF1A1526),
    surfaceAlt: Color(0xFF221B31),
    ink: Color(0xFFF7F1FA),
    muted: Color(0xFFA79FB8),
    line: Color(0x1FFFFFFF),
    primary: Color(0xFFFF7A70),
    onPrimary: Color(0xFF2A0B0E),
    secondary: Color(0xFFA38BFF),
    accent: Color(0xFF35D6C4),
    heroGradient: Brand.gradientWarm,
    cardShadow: [
      BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14)),
    ],
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  static ThemeData build(Palette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.coral,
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
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(bodyColor: p.ink, displayColor: p.ink)
          .copyWith(
            headlineLarge: base.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
              height: 1.08,
            ),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              height: 1.12,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
            titleLarge: base.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.45),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
            labelLarge: base.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
      iconTheme: IconThemeData(color: p.ink),
      dividerColor: p.line,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(color: p.bg, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
