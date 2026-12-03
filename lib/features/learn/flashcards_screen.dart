import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key, required this.learningLang});
  final String learningLang;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  late final List<Flashcard> _cards = flashcardsFor(widget.learningLang);
  int _index = 0;
  bool _revealed = false;
  bool _finished = false;

  void _next() {
    if (!_revealed) {
      setState(() => _revealed = true);
      return;
    }
    if (_index >= _cards.length - 1) {
      setState(() => _finished = true);
      context.read<AppState>().addXp(10);
      return;
    }
    setState(() {
      _index++;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);
    final card = _cards[_index];

    return AppScaffold(
      title: l.flashcards,
      subtitle: '${_index + 1} / ${_cards.length}',
      emoji: '🃏',
      showBack: true,
      padding: EdgeInsets.zero,
      child: _finished
          ? _DoneView(
              onRestart: () => setState(() {
                _index = 0;
                _revealed = false;
                _finished = false;
              }),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / _cards.length,
                      minHeight: 6,
                      backgroundColor: p.surfaceAlt,
                      valueColor: const AlwaysStoppedAnimation(Brand.teal),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _revealed = !_revealed),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (child, anim) {
                          return FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.96, end: 1)
                                  .animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: _revealed
                            ? _BackCard(
                                key: ValueKey('back$_index'),
                                card: card,
                                language: widget.learningLang,
                              )
                            : _FrontCard(
                                key: ValueKey('front$_index'),
                                card: card,
                                language: widget.learningLang,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _revealed ? l.flipCard : l.showAnswer,
                    style: TextStyle(color: p.muted, fontSize: 11),
                  ),
                  const SizedBox(height: 14),
                  GradientButton(
                    label: _index >= _cards.length - 1 && _revealed
                        ? l.done
                        : l.nextCard,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
    );
  }
}

class _FrontCard extends StatelessWidget {
  const _FrontCard({super.key, required this.card, required this.language});
  final Flashcard card;
  final String language;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Brand.teal.withValues(alpha: p.isDark ? 0.4 : 0.16),
            Brand.indigo.withValues(alpha: p.isDark ? 0.32 : 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
        boxShadow: p.cardShadow,
      ),
      padding: const EdgeInsets.all(26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: p.line),
            ),
            child: Text(
              language.toUpperCase(),
              style: TextStyle(
                color: p.muted,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            card.front,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 34,
              height: 1.3,
            ),
          ),
          if (card.roman.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              card.roman,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Brand.coral,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.touch_app_rounded, size: 14, color: p.muted),
              const SizedBox(width: 5),
              Text(
                l.flipCard,
                style: TextStyle(color: p.muted, fontSize: 10.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BackCard extends StatelessWidget {
  const _BackCard({super.key, required this.card, required this.language});
  final Flashcard card;
  final String language;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
        boxShadow: p.cardShadow,
      ),
      padding: const EdgeInsets.all(26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('💡', style: TextStyle(fontSize: 30)),
          const SizedBox(height: 16),
          Text(
            card.back,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 30,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
            child: Text(
              card.example,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l.flipCard,
            style: TextStyle(color: p.muted, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.onRestart});
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌟', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 14),
            Text(
              l.lessonDone,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 23),
            ),
            const SizedBox(height: 8),
            const Text(
              '+10 XP',
              style: TextStyle(
                color: Brand.amber,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(
              label: l.nextCard,
              onPressed: onRestart,
              expand: false,
            ),
            const SizedBox(height: 10),
            GhostButton(
              label: l.back,
              onPressed: () => Navigator.maybePop(context),
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}
