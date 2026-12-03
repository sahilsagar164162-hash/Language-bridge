import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';

class PronunciationScreen extends StatefulWidget {
  const PronunciationScreen({super.key, required this.learningLang});
  final String learningLang;

  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen> {
  late final List<PronunciationPhrase> _phrases =
      pronunciationFor(widget.learningLang);
  int _index = 0;
  bool _listening = false;
  bool _done = false;

  Future<void> _listen() async {
    if (_listening) return;
    setState(() => _listening = true);
    // A real recording/score pipeline arrives with the audio milestone.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _next() async {
    if (_index >= _phrases.length - 1) {
      setState(() => _done = true);
      await context.read<AppState>().pronunciationDone();
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);

    if (_done) {
      return AppScaffold(
        title: l.speak,
        emoji: '🎤',
        showBack: true,
        child: Center(
          child: EmptyState(
            emoji: '🗣️',
            title: l.lessonDone,
            body: l.pronunciationBody,
            action: Column(
              children: [
                const Text(
                  '+5 XP',
                  style: TextStyle(
                    color: Brand.amber,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: l.done,
                  onPressed: () => Navigator.maybePop(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final phrase = _phrases[_index];
    return AppScaffold(
      title: l.pronunciationTitle,
      subtitle: '${_index + 1} / ${_phrases.length}',
      emoji: '🎤',
      showBack: true,
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (_index + 1) / _phrases.length,
                minHeight: 6,
                backgroundColor: p.surfaceAlt,
                valueColor: const AlwaysStoppedAnimation(Brand.amber),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l.pronunciationBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 11, height: 1.45),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SoftCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      phrase.target,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 27,
                        height: 1.45,
                      ),
                    ),
                    if (phrase.roman.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        phrase.roman,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Brand.coral,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      phrase.meaning,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _ListenButton(
                      listening: _listening,
                      onTap: _listen,
                      label: l.listenRepeat,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.iSaidIt,
              icon: Icons.mic_rounded,
              onPressed: _next,
            ),
          ],
        ),
      ),
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({
    required this.listening,
    required this.onTap,
    required this.label,
  });

  final bool listening;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          gradient: listening ? Brand.gradientFresh : null,
          color: listening ? null : p.surfaceAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (listening)
              const WaveBars(bars: 16, height: 28, color: Colors.white)
            else
              Icon(Icons.volume_up_rounded, size: 30, color: p.primary),
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                color: listening ? Colors.white : p.muted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
