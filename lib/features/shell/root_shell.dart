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
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + MediaQuery.paddingOf(context).bottom * 0.1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            decoration: BoxDecoration(
              color: p.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: p.line),
              boxShadow: p.cardShadow,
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
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            gradient: selected ? p.heroGradient : null,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 21,
                color: selected ? Colors.white : p.muted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : p.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
