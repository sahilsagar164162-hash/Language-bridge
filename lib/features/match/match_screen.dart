import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/languages.dart';
import '../../data/match_engine.dart';
import '../../data/models.dart';
import '../chat/chat_screen.dart';
import '../tutor/tutor_screen.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  MatchFilters _filters = const MatchFilters();
  bool _searching = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _searching = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _rescan() {
    setState(() => _searching = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _searching = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l = context.l10n;
    final p = Palette.of(context);
    final results = state.ranked(_filters);
    final onlineCount = state.onlinePartners.length;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.matchTitle,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.matchSubtitle,
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 11.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: Icons.tune_rounded,
                      tooltip: l.filters,
                      onPressed: () => _openFilters(state),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SearchBanner(
                  searching: _searching,
                  onlineCount: onlineCount,
                  filtersActive: _filters.isActive,
                  onRescan: _rescan,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: l.allLevels,
                        selected: _filters.level != null,
                        onTap: () => setState(() {
                          _filters = _filters.level != null
                              ? _filters.copyWith(clearLevel: true)
                              : _filters.copyWith(level: state.profile?.level);
                        }),
                      ),
                      const SizedBox(width: 7),
                      _FilterChip(
                        label: l.filterOnline,
                        icon: Icons.bolt_rounded,
                        selected: _filters.onlineOnly,
                        onTap: () => setState(() {
                          _filters = _filters.copyWith(
                            onlineOnly: !_filters.onlineOnly,
                          );
                        }),
                      ),
                      const SizedBox(width: 7),
                      _FilterChip(
                        label: l.anyInterest,
                        selected: _filters.interest != null,
                        onTap: () => _openFilters(state),
                      ),
                      const SizedBox(width: 7),
                      _FilterChip(
                        label: l.filters,
                        icon: Icons.tune_rounded,
                        selected: _filters.isActive,
                        onTap: () => _openFilters(state),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: _searching
                  ? _SearchingView(
                      key: const ValueKey('searching'),
                      count: onlineCount,
                    )
                  : results.isEmpty
                      ? _NoPartners(
                          key: const ValueKey('empty'),
                          onPractice: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TutorScreen(),
                            ),
                          ),
                        )
                      : ListView.separated(
                          key: const ValueKey('results'),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                          itemCount: results.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 11),
                          itemBuilder: (context, i) {
                            return FadeSlideIn(
                              delay: Duration(milliseconds: 35 * i),
                              child: _PartnerCard(
                                result: results[i],
                                onTap: () => _openChat(results[i].partner),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(Partner partner) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(partnerId: partner.id)),
    );
  }

  void _openFilters(AppState state) {
    final l = context.l10n;
    var draft = _filters;
    showAppSheet(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(
                title: l.filters,
                subtitle: l.matchSubtitle,
                emoji: '🎛️',
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l.filterOnline,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      value: draft.onlineOnly,
                      activeThumbColor: Brand.coral,
                      onChanged: (v) => setSheet(
                        () => draft = draft.copyWith(onlineOnly: v),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.filterLevel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        _FilterChip(
                          label: l.allLevels,
                          selected: draft.level == null,
                          onTap: () => setSheet(
                            () => draft = draft.copyWith(clearLevel: true),
                          ),
                        ),
                        ...CefrLevel.values.map(
                          (lv) => _FilterChip(
                            label: '${lv.code} · ${l.level(lv)}',
                            selected: draft.level == lv,
                            onTap: () => setSheet(
                              () => draft = draft.copyWith(level: lv),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l.filterInterests,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        _FilterChip(
                          label: l.anyInterest,
                          selected: draft.interest == null,
                          onTap: () => setSheet(
                            () => draft = draft.copyWith(clearInterest: true),
                          ),
                        ),
                        ...kInterests.map(
                          (i) => _FilterChip(
                            label: l.interest(i),
                            emoji: kInterestEmoji[i],
                            selected: draft.interest == i,
                            onTap: () => setSheet(
                              () => draft = draft.copyWith(interest: i),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: GhostButton(
                        label: l.resetFilters,
                        onPressed: () => setSheet(
                          () => draft = const MatchFilters(),
                        ),
                        height: 48,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        label: l.done,
                        height: 48,
                        onPressed: () {
                          setState(() => _filters = draft);
                          Navigator.pop(ctx);
                          _rescan();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchBanner extends StatelessWidget {
  const _SearchBanner({
    required this.searching,
    required this.onlineCount,
    required this.filtersActive,
    required this.onRescan,
  });

  final bool searching;
  final int onlineCount;
  final bool filtersActive;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      radius: 20,
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (searching)
                  const _PulseRing()
                else
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Brand.teal.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                  ),
                Icon(
                  searching ? Icons.radar_rounded : Icons.check_rounded,
                  size: 20,
                  color: searching ? Brand.coral : Brand.teal,
                ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  searching ? l.searching : l.partnersFound(onlineCount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  searching ? l.searchingSubtitle : l.matchSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
          if (!searching)
            RoundIconButton(
              icon: Icons.refresh_rounded,
              size: 36,
              onPressed: onRescan,
            ),
        ],
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  const _PulseRing();

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 24 + 18 * _c.value,
              height: 24 + 18 * _c.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Brand.coral.withValues(alpha: 1 - _c.value),
                  width: 1.6,
                ),
              ),
            ),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Brand.coral.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchingView extends StatelessWidget {
  const _SearchingView({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WaveBars(bars: 22, height: 42, color: Brand.coral),
            const SizedBox(height: 22),
            Text(
              l.searching,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                  ),
            ),
            const SizedBox(height: 7),
            Text(
              l.searchingSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 12.5, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoPartners extends StatelessWidget {
  const _NoPartners({super.key, required this.onPractice});
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
      child: Center(
        child: EmptyState(
          emoji: '🌙',
          title: l.noPartnersTitle,
          body: l.noPartnersBody,
          action: GradientButton(
            label: l.practiceWithAi,
            icon: Icons.auto_awesome_rounded,
            onPressed: onPractice,
          ),
        ),
      ),
    );
  }
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({required this.result, required this.onTap});
  final MatchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final partner = result.partner;

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarBubble(
            emoji: partner.avatar,
            seed: partner.id,
            size: 58,
            online: partner.online,
            ring: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        partner.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ),
                      ),
                    ),
                    _MatchBadge(percent: result.score),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      partner.online ? l.online : l.offline,
                      style: TextStyle(
                        color: partner.online ? Brand.teal : p.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ' · ${partner.level.code} · ${partner.rating.toStringAsFixed(1)} ★',
                      style: TextStyle(color: p.muted, fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      text: languageName(partner.nativeLang),
                      emoji: languageByCode(partner.nativeLang).flag,
                      dense: true,
                    ),
                    Pill(
                      text: languageName(partner.learningLang),
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  partner.bio,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 11.5, height: 1.4),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        children: [
                          for (final r in result.reasons.take(2))
                            _ReasonTag(reason: r),
                          if (result.reasons.isEmpty)
                            _ReasonTag(reason: MatchReason.pair, faded: true),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: p.heroGradient,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.waving_hand_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            l.sayHi,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({required this.percent});
  final int percent;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Brand.teal.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        context.l10n.matchPercent(percent),
        style: TextStyle(
          color: p.isDark ? Brand.mint : Brand.teal,
          fontWeight: FontWeight.w800,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _ReasonTag extends StatelessWidget {
  const _ReasonTag({required this.reason, this.faded = false});
  final MatchReason reason;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);
    final label = switch (reason) {
      MatchReason.pair => l.matchReasonPair,
      MatchReason.interests => l.matchReasonInterests,
      MatchReason.level => l.matchReasonLevel,
      MatchReason.timezone => l.matchReasonTimezone,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 11,
          color: faded ? p.muted : Brand.teal,
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            color: faded ? p.muted : p.ink.withValues(alpha: 0.75),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.emoji,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? p.heroGradient : null,
          color: selected ? null : p.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? Colors.transparent : p.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[
              Text(emoji!, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 5),
            ],
            if (icon != null) ...[
              Icon(icon, size: 13, color: selected ? Colors.white : p.muted),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: selected ? Colors.white : p.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
