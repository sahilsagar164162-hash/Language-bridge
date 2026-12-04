import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../home/home_screen.dart';
import '../learn/learn_screen.dart';
import '../match/match_screen.dart';
import '../profile/profile_screen.dart';
import '../tutor/tutor_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkBadges());
  }

  void _checkBadges() {
    final state = context.read<AppState>();
    final badges = state.takeNewBadges();
    if (badges.isEmpty || !mounted) return;
    final b = badges.first;
    final l = context.l10n;
    showToast(
      context,
      '${b.emoji}  ${l.yourBadges}: ${b.title.resolve(context.locale)}',
    );
  }

  void _go(int i) {
    setState(() => _index = i);
    _checkBadges();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);
    final pages = [
      HomeScreen(onNavigate: _go),
      const MatchScreen(),
      const LearnScreen(),
      const TutorScreen(asTab: true),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: AppBackground(
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            0,
            14,
            10 + MediaQuery.paddingOf(context).bottom * 0.1,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  color: p.surface.withValues(alpha: p.isDark ? 0.72 : 0.82),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.09),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: p.isDark ? 0.55 : 0.12,
                      ),
                      blurRadius: 34,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: l.navHome,
                      selected: _index == 0,
                      onTap: () => _go(0),
                    ),
                    _NavItem(
                      icon: Icons.favorite_rounded,
                      label: l.navMatch,
                      selected: _index == 1,
                      onTap: () => _go(1),
                    ),
                    _NavItem(
                      icon: Icons.school_rounded,
                      label: l.navLearn,
                      selected: _index == 2,
                      onTap: () => _go(2),
                    ),
                    _NavItem(
                      icon: Icons.auto_awesome_rounded,
                      label: l.navTutor,
                      selected: _index == 3,
                      onTap: () => _go(3),
                    ),
                    _NavItem(
                      icon: Icons.person_rounded,
                      label: l.navProfile,
                      selected: _index == 4,
                      onTap: () => _go(4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            gradient: selected ? p.heroGradient : null,
            borderRadius: BorderRadius.circular(22),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Brand.rose.withValues(alpha: 0.4),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  icon,
                  size: 21,
                  color: selected ? Colors.white : p.muted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : p.muted.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
