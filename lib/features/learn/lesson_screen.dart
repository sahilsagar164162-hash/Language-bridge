import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/languages.dart';
import '../../data/models.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _playing = -1;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l = context.l10n;
    final p = Palette.of(context);
    final me = state.profile!;
    final locale = context.locale;
    final complete = state.completedLessons.contains(widget.lesson.id);

    return AppScaffold(
      title: widget.lesson.title.resolve(locale),
      subtitle:
          '${widget.lesson.level.code} · ${l.minutes(widget.lesson.minutes)} · ${l.xpShort(widget.lesson.xp)}',
      emoji: widget.lesson.emoji,
      showBack: true,
      padding: EdgeInsets.zero,
      bottomBar: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: complete
            ? GhostButton(
                label: l.done,
                icon: Icons.check_rounded,
                onPressed: () => Navigator.maybePop(context),
              )
            : GradientButton(
                label: l.markComplete,
                icon: Icons.check_rounded,
                onPressed: () => _finish(state),
              ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        children: [
          SoftCard(
            gradient: LinearGradient(
              colors: [
                Brand.coral.withValues(alpha: p.isDark ? 0.32 : 0.12),
                Brand.violet.withValues(alpha: p.isDark ? 0.28 : 0.10),
              ],
            ),
            child: Row(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.lesson.description.resolve(locale),
                    style: TextStyle(
                      color: p.ink.withValues(alpha: 0.85),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: languageName(me.learningLang),
            action: '${widget.lesson.phrases.length} ${l.phrases}',
          ),
          for (var i = 0; i < widget.lesson.phrases.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  padding: const EdgeInsets.all(15),
                  radius: 20,
                  onTap: () async {
                    setState(() => _playing = i);
                    await Future<void>.delayed(
                      const Duration(milliseconds: 1600),
                    );
                    if (mounted) setState(() => _playing = -1);
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: p.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _playing == i
                              ? Icons.graphic_eq_rounded
                              : Icons.volume_up_rounded,
                          size: 18,
                          color: p.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.lesson.phrases[i].target,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                height: 1.4,
                                color: p.ink,
                              ),
                            ),
                            if (widget
                                .lesson.phrases[i].roman.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.lesson.phrases[i].roman,
                                style: TextStyle(
                                  color: p.primary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 5),
                            Text(
                              widget.lesson.phrases[i].native,
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_playing == i)
                        WaveBars(
                          bars: 5,
                          height: 20,
                          color: p.primary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 13,
                color: Brand.teal,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.safetyNotice,
                  style: TextStyle(color: p.muted, fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _finish(AppState state) async {
    await state.markLessonComplete(widget.lesson);
    if (!mounted) return;
    final l = context.l10n;
    await showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                gradient: Brand.gradientWarm,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🎉', style: TextStyle(fontSize: 42)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l.lessonDone,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Brand.amber.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                l.xpEarned(widget.lesson.xp),
                style: const TextStyle(
                  color: Brand.amber,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 18),
            GradientButton(
              label: l.done,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
    if (mounted) Navigator.maybePop(context);
  }
}
