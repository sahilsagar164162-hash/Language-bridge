import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/l10n_ext.dart';
import 'core/theme.dart';
import 'data/app_state.dart';
import 'data/languages.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/root_shell.dart';

class BhashaBridgeApp extends StatelessWidget {
  const BhashaBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'BhashaBridge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Palette.light),
      darkTheme: AppTheme.build(Palette.dark),
      themeMode: state.themeMode,
      locale: state.locale,
      supportedLocales: kSupportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return supported.first;
        for (final s in supported) {
          if (s.languageCode == locale.languageCode) return s;
        }
        return supported.first;
      },
      home: state.onboarded && state.profile != null
          ? const RootShell()
          : const OnboardingScreen(),
    );
  }
}
