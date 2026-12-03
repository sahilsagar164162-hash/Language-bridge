import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import 'flashcards_screen.dart';
import 'lesson_screen.dart';
import 'pronunciation_screen.dart';
import 'quiz_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.profile!;
    final l = context.l10n;
    final p = Palette.of(context);
    final locale = context.locale;
    final lessons = lessonsFor(me.learningLang);
    final done = lessons.where((x) => state.completedLessons.contains(x.id)).length;
    final progress = lessons.isEmpty ? 0.0 : done / lessons.length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.learnTitle,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontSize: 25),
                ),
                const SizedBox(height: 3),
                Text(
                  l.learnSubtitle,
                  style: TextStyle(color: p.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 50),
            child: SoftCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  _LevelRing(
                    level: state.level,
                    progress: state.xpIntoLevel / 100,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _Stat(
                              icon: Icons.local_fire_department_rounded,
                              color: Brand.coral,
                              value: '${state.streak}',
                              label: l.streakTitle,
                            ),
                            const SizedBox(width: 16),
                            _Stat(
                              icon: Icons.bolt_rounded,
                              color: Brand.amber,
                              value: '${state.xp}',
                              label: l.totalXp,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l.dayStreak(state.streak),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        Text(
                          '${state.xpIntoLevel} / 100 XP',
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(title: l.yourBadges),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: kBadges.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (context, i) {
                final b = kBadges[i];
                final earned = state.hasBadge(b.id);
                return _BadgeTile(badge: b, earned: earned);
              },
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(title: l.lessons),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 11,
            mainAxisSpacing: 11,
            childAspectRatio: 1.12,
            children: [
              _PracticeCard(
                emoji: '📚',
                title: l.lessons,
                subtitle: '${done}/${lessons.length}',
                gradient: Brand.gradientWarm,
                onTap: () {
                  if (lessons.isEmpty) return;
                  final next = lessons.firstWhere(
                    (x) => !state.completedLessons.contains(x.id),
                    orElse: () => lessons.last,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LessonScreen(lesson: next),
                    ),
                  );
                },
              ),
              _PracticeCard(
                emoji: '🃏',
                title: l.flashcards,
                subtitle: l.flashcards,
                gradient: const LinearGradient(
                  colors: [Color(0xFF16C7B3), Color(0xFF3F8CFF)],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlashcardsScreen(
                      learningLang: me.learningLang,
                    ),
                  ),
                ),
              ),
              _PracticeCard(
                emoji: '🎯',
                title: l.quiz,
                subtitle: '5 ${l.quiz.toLowerCase()}',
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B6BFF), Color(0xFFB45CFF)],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(learningLang: me.learningLang),
                  ),
                ),
              ),
              _PracticeCard(
                emoji: '🎤',
                title: l.speak,
                subtitle: l.pronunciationTitle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB020), Color(0xFFFF6B4A)],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PronunciationScreen(
                      learningLang: me.learningLang,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SectionHeader(title: l.learningPath),
          ...lessons.map((lesson) {
            final complete = state.completedLessons.contains(lesson.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: SoftCard(
                padding: const EdgeInsets.all(14),
                radius: 20,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(lesson: lesson),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: complete
                            ? Brand.teal.withValues(alpha: 0.14)
                            : p.surfaceAlt,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: complete
                            ? const Icon(
                                Icons.check_rounded,
                                color: Brand.teal,
                                size: 22,
                              )
                            : Text(
                                lesson.emoji,
                                style: const TextStyle(fontSize: 21),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson.title.resolve(locale),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${lesson.level.code} · ${l.minutes(lesson.minutes)} · ${l.xpShort(lesson.xp)}',
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!complete)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: p.primary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          l.startLesson,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          SoftCard(
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Brand.violet.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.insights_rounded,
                    color: Brand.violet,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${(progress * 100).round()}% ${l.learningPath}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        l.questionsAnswered,
                        style: TextStyle(color: p.muted, fontSize: 10.5),
                      ),
                    ],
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

class _LevelRing extends StatelessWidget {
  const _LevelRing({required this.level, required this.progress});
  final int level;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 74,
            height: 74,
            child: CircularProgressIndicator(
              value: math.max(0.03, progress),
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: p.surfaceAlt,
              valueColor: const AlwaysStoppedAnimation(Brand.coral),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$level',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  height: 1,
                ),
              ),
              Text(
                context.l10n.levelLabel,
                style: TextStyle(
                  color: p.muted,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                height: 1.1,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: p.muted, fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.earned});
  final BadgeDef badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tooltip(
      message: badge.requirement.resolve(context.locale),
      child: Container(
        width: 92,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        decoration: BoxDecoration(
          color: earned ? p.surface : p.surface.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: earned ? Brand.amber.withValues(alpha: 0.45) : p.line,
          ),
        ),
        child: Column(
          children: [
            Text(
              earned ? badge.emoji : '🔒',
              style: TextStyle(
                fontSize: 22,
                color: earned ? null : p.muted,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              badge.title.resolve(context.locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 9.5,
                color: earned ? p.ink : p.muted,
              ),
            ),
            Text(
              earned ? '✓' : '·',
              style: TextStyle(
                color: earned ? Brand.teal : p.muted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: EdgeInsets.zero,
      radius: 22,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.all(15),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -22,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 26)),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
