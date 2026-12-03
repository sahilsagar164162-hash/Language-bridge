import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.learningLang});
  final String learningLang;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions = quizFor(widget.learningLang);
  int _index = 0;
  int _selected = -1;
  bool _answered = false;
  int _correct = 0;
  bool _finished = false;

  void _choose(int i) {
    if (_answered) return;
    setState(() {
      _selected = i;
      _answered = true;
      if (i == _questions[_index].correctIndex) _correct++;
    });
  }

  Future<void> _next() async {
    if (!_answered) return;
    if (_index >= _questions.length - 1) {
      setState(() => _finished = true);
      await context
          .read<AppState>()
          .quizFinished(_correct, _questions.length);
      return;
    }
    setState(() {
      _index++;
      _selected = -1;
      _answered = false;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = -1;
      _answered = false;
      _correct = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);

    return AppScaffold(
      title: l.quiz,
      subtitle: _finished
          ? l.scoreLabel(_correct, _questions.length)
          : '${_index + 1} / ${_questions.length}',
      emoji: '🎯',
      showBack: true,
      padding: EdgeInsets.zero,
      child: _finished
          ? _QuizDone(
              correct: _correct,
              total: _questions.length,
              onRestart: _restart,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_index + (_answered ? 1 : 0)) /
                          _questions.length,
                      minHeight: 6,
                      backgroundColor: p.surfaceAlt,
                      valueColor: const AlwaysStoppedAnimation(Brand.violet),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l.questionsAnswered,
                    style: TextStyle(color: p.muted, fontSize: 10.5),
                  ),
                  const SizedBox(height: 10),
                  SoftCard(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      _questions[_index].prompt,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _questions[_index].options.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 9),
                      itemBuilder: (context, i) {
                        final q = _questions[_index];
                        final correct = i == q.correctIndex;
                        final chosen = i == _selected;
                        Color? bg;
                        Color? border;
                        IconData? mark;
                        if (_answered) {
                          if (correct) {
                            bg = Brand.teal.withValues(alpha: 0.12);
                            border = Brand.teal;
                            mark = Icons.check_circle_rounded;
                          } else if (chosen) {
                            bg = Brand.coral.withValues(alpha: 0.10);
                            border = Brand.coral;
                            mark = Icons.cancel_rounded;
                          }
                        }
                        return GestureDetector(
                          onTap: () => _choose(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: bg ?? p.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: border ?? p.line,
                                width: border != null ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: p.surfaceAlt,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(65 + i),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: p.muted,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    q.options[i],
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      height: 1.4,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                if (mark != null)
                                  Icon(
                                    mark,
                                    size: 20,
                                    color: correct ? Brand.teal : Brand.coral,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_answered) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Brand.amber.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Brand.amber.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 15,
                            color: Brand.amber,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              _questions[_index].note,
                              style: TextStyle(
                                color: p.ink.withValues(alpha: 0.85),
                                fontSize: 11.5,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  GradientButton(
                    label: _index >= _questions.length - 1
                        ? l.done
                        : l.continueLabel,
                    onPressed: _answered ? _next : null,
                    icon: Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
    );
  }
}

class _QuizDone extends StatelessWidget {
  const _QuizDone({
    required this.correct,
    required this.total,
    required this.onRestart,
  });

  final int correct;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);
    final ratio = total == 0 ? 0.0 : correct / total;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 130,
              height: 130,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 130,
                    height: 130,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 11,
                      strokeCap: StrokeCap.round,
                      backgroundColor: p.surfaceAlt,
                      valueColor: const AlwaysStoppedAnimation(Brand.teal),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(ratio * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 28,
                        ),
                      ),
                      Text(
                        l.correct,
                        style: TextStyle(color: p.muted, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l.quizDone,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 23),
            ),
            const SizedBox(height: 6),
            Text(
              l.scoreLabel(correct, total),
              style: TextStyle(color: p.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Brand.amber.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                l.xpEarned(correct * 5),
                style: const TextStyle(
                  color: Brand.amber,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(label: l.tryAgain, onPressed: onRestart),
            const SizedBox(height: 10),
            GhostButton(
              label: l.done,
              onPressed: () => Navigator.maybePop(context),
            ),
          ],
        ),
      ),
    );
  }
}
