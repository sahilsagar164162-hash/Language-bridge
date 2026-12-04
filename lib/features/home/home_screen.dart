import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/languages.dart';
import '../../data/models.dart';
import '../chat/chat_screen.dart';
import '../learn/lesson_screen.dart';
import '../tutor/tutor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _topicIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.profile!;
    final l = context.l10n;
    final p = Palette.of(context);
    final locale = context.locale;

    final online = state.onlinePartners.take(8).toList();
    final lessons = lessonsFor(me.learningLang);
    final nextLesson = lessons.firstWhere(
      (x) => !state.completedLessons.contains(x.id),
      orElse: () => lessons.last,
    );
    final done = lessons
        .where((x) => state.completedLessons.contains(x.id))
        .length;
    final progress = lessons.isEmpty ? 0.0 : done / lessons.length;
    final topic = kTopicCards[_topicIndex % kTopicCards.length];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: Brand.gradientAurora,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Brand.rose.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🌉', style: TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                          letterSpacing: -0.7,
                        ),
                      ),
                      Text(
                        '${languageByCode(me.nativeLang).flag} '
                        '${languageName(me.nativeLang)}  ↔  '
                        '${languageName(me.learningLang)} '
                        '${languageByCode(me.learningLang).flag}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                _StreakFlame(streak: state.streak),
                const SizedBox(width: 9),
                GestureDetector(
                  onTap: () => widget.onNavigate(4),
                  child: AvatarBubble(
                    emoji: me.avatar,
                    seed: me.name,
                    size: 42,
                    ring: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FadeSlideIn(
            delay: const Duration(milliseconds: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.homeGreeting(me.name.split(' ').first),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 30, height: 1.05),
                ),
                const SizedBox(height: 3),
                Text(
                  l.homeSubtitle,
                  style: TextStyle(color: p.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (online.isNotEmpty) ...[
            FadeSlideIn(
              delay: const Duration(milliseconds: 50),
              child: SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: online.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 13),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _StoryBubble(
                        emoji: me.avatar,
                        label: l.youLabel,
                        seed: me.name,
                        isMine: true,
                        onTap: () => widget.onNavigate(4),
                      );
                    }
                    final partner = online[i - 1];
                    return _StoryBubble(
                      emoji: partner.avatar,
                      label: partner.name.split(' ').first,
                      seed: partner.id,
                      online: partner.online,
                      onTap: () => _openChat(partner),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    icon: Icons.local_fire_department_rounded,
                    color: Brand.coral,
                    value: '${state.streak}',
                    label: l.streakLabel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.bolt_rounded,
                    color: Brand.amber,
                    value: '${state.xp}',
                    label: l.xpLabel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.military_tech_rounded,
                    color: Brand.violet,
                    value: '${state.level}',
                    label: l.levelLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Hero: find a partner
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: SoftCard(
              padding: EdgeInsets.zero,
              gradient: p.heroGradient,
              border: false,
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    top: -40,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 40,
                    bottom: -60,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 28,
                    child: Opacity(
                      opacity: 0.18,
                      child: Text(
                        '🌍',
                        style: TextStyle(
                          fontSize: 118,
                          shadows: [
                            Shadow(
                              color: Colors.white.withValues(alpha: 0.25),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF7CF7C4),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${online.length} ${l.onlineNow.toLowerCase()}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l.matchCtaTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 26,
                            height: 1.08,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          l.matchCtaSubtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => widget.onNavigate(1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.favorite_rounded,
                                      size: 17,
                                      color: Brand.coral,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      l.findPartner,
                                      style: const TextStyle(
                                        color: Brand.coral,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 40,
                              child: Stack(
                                children: [
                                  for (
                                    var i = 0;
                                    i < online.take(4).length;
                                    i++
                                  )
                                    Positioned(
                                      left: i * 22.0,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: AvatarBubble(
                                          emoji: online[i].avatar,
                                          seed: online[i].id,
                                          size: 34,
                                        ),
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
            ),
          ),

          const SizedBox(height: 24),
          SectionHeader(
            title: l.onlineNow,
            action: l.seeAll,
            onAction: () => widget.onNavigate(1),
          ),
          if (online.isEmpty)
            SoftCard(
              child: Text(
                l.noPartnersBody,
                style: TextStyle(color: p.muted, fontSize: 13, height: 1.5),
              ),
            )
          else
            SizedBox(
              height: 198,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: online.length,
                separatorBuilder: (_, __) => const SizedBox(width: 11),
                itemBuilder: (context, i) {
                  final partner = online[i];
                  return _OnlineCard(
                    partner: partner,
                    onTap: () => _openChat(partner),
                  );
                },
              ),
            ),

          const SizedBox(height: 24),
          SectionHeader(
            title: l.todaysTopic,
            action: l.drawCard,
            onAction: () => setState(() => _topicIndex++),
          ),
          FadeSlideIn(
            key: ValueKey(topic.id),
            child: SoftCard(
              onTap: () => _openTopic(topic),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: topic.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        topic.emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.title.resolve(locale),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          topic.prompt.resolve(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 11.8,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.muted, size: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: SoftCard(
              onTap: () => _openTutor(context),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Brand.violet.withValues(alpha: p.isDark ? 0.45 : 0.16),
                  Brand.indigo.withValues(alpha: p.isDark ? 0.35 : 0.12),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      gradient: Brand.gradientCool,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('✨', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.aiTutorTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l.aiTutorSubtitle,
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 11.8,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: p.line),
                    ),
                    child: Text(
                      '${state.aiLimit - state.aiUsed}',
                      style: TextStyle(
                        color: p.secondary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          SectionHeader(
            title: l.learningPath,
            action: l.seeAll,
            onAction: () => widget.onNavigate(2),
          ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      nextLesson.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextLesson.title.resolve(locale),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${l.minutes(nextLesson.minutes)} · ${l.xpShort(nextLesson.xp)}',
                            style: TextStyle(color: p.muted, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        color: p.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: math.max(progress, 0.02),
                    minHeight: 7,
                    backgroundColor: p.surfaceAlt,
                    valueColor: AlwaysStoppedAnimation(p.primary),
                  ),
                ),
                const SizedBox(height: 14),
                GradientButton(
                  label: l.continueLearning,
                  icon: Icons.play_arrow_rounded,
                  height: 46,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LessonScreen(lesson: nextLesson),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                Icon(Icons.science_outlined, size: 15, color: p.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.demoModeBody,
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 10.8,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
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

  void _openTopic(TopicCard topic) {
    final online = context.read<AppState>().onlinePartners;
    final partner = online.isEmpty ? null : online.first;
    if (partner == null) {
      showToast(context, context.l10n.noPartnersTitle);
      widget.onNavigate(1);
      return;
    }
    context.read<AppState>().setTopic(
      partner.id,
      topic.prompt.resolve(context.locale),
    );
    _openChat(partner);
  }

  void _openTutor(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const TutorScreen()));
  }
}

class _StreakFlame extends StatelessWidget {
  const _StreakFlame({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB020), Color(0xFFFF6B4A)],
        ),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: Brand.amber.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          Text(
            '$streak',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.muted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  const _StoryBubble({
    required this.emoji,
    required this.label,
    required this.seed,
    required this.onTap,
    this.online,
    this.isMine = false,
  });

  final String emoji;
  final String label;
  final String seed;
  final VoidCallback onTap;
  final bool? online;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 66,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarBubble(
                  emoji: emoji,
                  seed: seed,
                  size: 58,
                  ring: true,
                  online: online,
                ),
                if (isMine)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: BoxDecoration(
                        gradient: p.heroGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.bg, width: 2),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isMine ? p.ink : p.muted,
                fontSize: 10,
                fontWeight: isMine ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.partner, required this.onTap});
  final Partner partner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final cover = Brand.coverGradient(partner.id);

    return SizedBox(
      width: 148,
      child: SoftCard(
        padding: EdgeInsets.zero,
        radius: 22,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Container(
                height: 92,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -18,
                      bottom: -30,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        partner.avatar,
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.26),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          partner.level.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 9,
                      right: 9,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: partner.online
                              ? const Color(0xFF7CF7C4)
                              : Colors.white54,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      partner.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${languageByCode(partner.nativeLang).flag} '
                      '${languageName(partner.nativeLang)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.muted, fontSize: 10.5),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${l.sayHi} →',
                        style: TextStyle(
                          color: p.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
