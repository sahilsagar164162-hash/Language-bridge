import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/ai_service.dart';
import '../../data/app_state.dart';
import '../../data/languages.dart';
import '../../data/models.dart';

class TutorScreen extends StatefulWidget {
  const TutorScreen({super.key, this.asTab = false});
  final bool asTab;

  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final Map<TutorMode, List<TutorMessage>> _histories = {};
  TutorMode _mode = TutorMode.conversation;
  String? _scenario;
  bool _thinking = false;
  bool _askedDisclosure = false;
  bool _sentBadge = false;
  String? _lastSent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppState>();
      state.refreshAiUsage();
      if (!state.aiDisclosureSeen) _showDisclosure();
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<TutorMessage> get _messages =>
      _histories.putIfAbsent(_mode, () => _seedFor(_mode));

  AppLocalizations get _l => context.l10n;

  List<TutorMessage> _seedFor(TutorMode mode) {
    final l = _l;
    final me = context.read<AppState>().profile!;
    final target = languageName(me.learningLang);
    final native = languageName(me.nativeLang);
    final text = switch (mode) {
      TutorMode.conversation => l.tutorGreetingConversation(target),
      TutorMode.grammar => l.tutorGreetingGrammar(target, native),
      TutorMode.translate => l.tutorGreetingTranslate(target, native),
      TutorMode.explain => l.tutorGreetingExplain(target, native),
      TutorMode.roleplay => l.tutorGreetingRoleplay,
    };
    return [TutorMessage(text: text, fromMe: false)];
  }

  void _selectMode(TutorMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _scenario = null;
    });
  }

  String get _hint {
    final me = context.read<AppState>().profile!;
    final target = languageName(me.learningLang);
    switch (_mode) {
      case TutorMode.conversation:
        return _l.tutorHint(target);
      case TutorMode.grammar:
        return _l.grammarHint(target);
      case TutorMode.translate:
        return _l.translateHintLabel;
      case TutorMode.explain:
        return _l.explainHint;
      case TutorMode.roleplay:
        return _l.roleplayHint;
    }
  }

  List<String> _suggestions() {
    final me = context.read<AppState>().profile!;
    switch (_mode) {
      case TutorMode.conversation:
        return me.learningLang == 'hi'
            ? ['मैं आज बहुत खुश हूँ।', 'मुझे चाय पसंद है।', 'मैं सीख रहा हूँ।']
            : ['I had a busy day.', 'I love learning new words.', 'Can we talk about food?'];
      case TutorMode.grammar:
        return me.learningLang == 'hi'
            ? ['मैं कल बाज़ार गया।', 'वह खाना खा रहा है।', 'हम स्कूल जाते हैं।']
            : ['I goed to the market yesterday.', 'She are my friend.', 'We is learning fast.'];
      case TutorMode.translate:
        return me.learningLang == 'hi'
            ? ['Good morning', 'Where is the station?', 'I am hungry']
            : ['सुप्रभात', 'स्टेशन कहाँ है?', 'मुझे भूख लगी है'];
      case TutorMode.explain:
        return me.learningLang == 'hi'
            ? ['कृपया', 'अच्छा', 'मिलते हैं']
            : ['serendipity', 'get along', 'used to'];
      case TutorMode.roleplay:
        return const [];
    }
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _thinking) return;
    final state = context.read<AppState>();
    if (!state.aiDisclosureSeen) {
      _showDisclosure();
      return;
    }
    final me = state.profile!;
    if (text.length > AppConfig.maxMessageLength) {
      showToast(context, _l.aiErrorTimeout);
      return;
    }

    _input.clear();
    _lastSent = text;
    final history = _messages;
    setState(() {
      history.add(TutorMessage(text: text, fromMe: true));
      _thinking = true;
    });
    _scrollDown();

    try {
      final reply = await state.ai.chat(
        userId: me.id,
        mode: _mode,
        messages: history,
        nativeLang: me.nativeLang,
        learningLang: me.learningLang,
        level: me.level,
        scenario: _scenario,
      );
      if (!mounted) return;
      setState(() {
        history.add(
          TutorMessage(
            text: reply.text.isEmpty ? _l.aiErrorGeneric : reply.text,
            fromMe: false,
            translation: reply.translation,
            note: reply.note,
            suggestions: reply.suggestions,
          ),
        );
        _thinking = false;
      });
      await state.noteAiUsage(
        used: reply.remaining >= 0 ? reply.limit - reply.remaining : null,
        limit: reply.limit >= 0 ? reply.limit : null,
      );
      if (!_sentBadge) {
        _sentBadge = true;
        await state.markAiChat();
      }
    } on AiLimitException {
      if (!mounted) return;
      setState(() {
        _thinking = false;
        history.add(
          TutorMessage(
            text: _l.dailyLimitReached,
            fromMe: false,
            isError: true,
            note: _l.dailyLimitBody,
          ),
        );
      });
    } on AiOfflineException {
      if (!mounted) return;
      setState(() {
        _thinking = false;
        history.add(
          TutorMessage(
            text: _l.aiOfflineTitle,
            fromMe: false,
            isError: true,
            note: '${_l.aiOfflineBody}\n${_l.aiSettingsHint(AppConfig.aiBaseUrl)}',
          ),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _thinking = false;
        history.add(
          TutorMessage(
            text: _l.aiErrorGeneric,
            fromMe: false,
            isError: true,
          ),
        );
      });
    }
    _scrollDown();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _showDisclosure() async {
    if (_askedDisclosure) return;
    _askedDisclosure = true;
    final l = _l;
    final state = context.read<AppState>();
    final ok = await showAppSheet<bool>(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('✨', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(
                l.aiDisclosureTitle,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 10),
              Text(
                l.aiDisclosureBody,
                style: TextStyle(
                  color: Palette.of(ctx).ink.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 10),
              _Notice(
                icon: Icons.lock_outline_rounded,
                color: Brand.coral,
                text: l.aiPrivacyBody,
              ),
              const SizedBox(height: 8),
              _Notice(
                icon: Icons.smart_toy_outlined,
                color: Brand.violet,
                text: l.aiNotHumanBody,
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: l.understood,
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) await state.markAiDisclosureSeen();
    if (mounted) setState(() {});
  }

  Future<void> _clear() async {
    final ok = await confirmDialog(
      context,
      title: _l.clearConversation,
      body: _l.clearChatConfirm,
      confirmLabel: _l.clearConversation,
      danger: true,
    );
    if (!ok) return;
    setState(() {
      _histories.remove(_mode);
      _scenario = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.profile;
    if (me == null) return const SizedBox.shrink();
    final p = Palette.of(context);
    final l = _l;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Row(
                  children: [
                    if (!widget.asTab)
                      RoundIconButton(
                        icon:
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                        onPressed: () => Navigator.maybePop(context),
                        background: p.surface.withValues(alpha: 0.7),
                      )
                    else
                      const SizedBox(width: 4),
                    const SizedBox(width: 8),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        gradient: Brand.gradientCool,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('✨', style: TextStyle(fontSize: 20)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.tutorTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            l.tutorSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.muted, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: Icons.delete_sweep_outlined,
                      size: 38,
                      background: p.surface.withValues(alpha: 0.7),
                      onPressed: _clear,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _UsagePill(
                used: state.aiUsed,
                limit: state.aiLimit,
                onTap: _showDisclosure,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    _ModeChip(
                      label: l.modeConversation,
                      emoji: '💬',
                      selected: _mode == TutorMode.conversation,
                      onTap: () => _selectMode(TutorMode.conversation),
                    ),
                    _ModeChip(
                      label: l.modeGrammar,
                      emoji: '📝',
                      selected: _mode == TutorMode.grammar,
                      onTap: () => _selectMode(TutorMode.grammar),
                    ),
                    _ModeChip(
                      label: l.modeTranslate,
                      emoji: '🔁',
                      selected: _mode == TutorMode.translate,
                      onTap: () => _selectMode(TutorMode.translate),
                    ),
                    _ModeChip(
                      label: l.modeExplain,
                      emoji: '💡',
                      selected: _mode == TutorMode.explain,
                      onTap: () => _selectMode(TutorMode.explain),
                    ),
                    _ModeChip(
                      label: l.modeRoleplay,
                      emoji: '🎭',
                      selected: _mode == TutorMode.roleplay,
                      onTap: () => _selectMode(TutorMode.roleplay),
                    ),
                  ],
                ),
              ),
              if (_mode == TutorMode.roleplay) _scenarioRow(l),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: _messages.length + (_thinking ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == _messages.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            const _MiraAvatar(),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: p.line),
                              ),
                              child: const TypingDots(),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l.thinking,
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final m = _messages[i];
                    final isLast = i == _messages.length - 1;
                    return _TutorBubble(
                      message: m,
                      showSuggestions: isLast && !_thinking,
                      onSuggestion: (s) => _send(s),
                      onRetry: m.isError ? () => _send(_lastSent) : null,
                    );
                  },
                ),
              ),
              if (state.aiDisclosureSeen)
                _TutorComposer(
                  controller: _input,
                  hint: _hint,
                  suggestions: _suggestions(),
                  thinking: _thinking,
                  onSend: _send,
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: GradientButton(
                    label: l.aiDisclosureTitle,
                    icon: Icons.shield_outlined,
                    onPressed: () {
                      _askedDisclosure = false;
                      _showDisclosure();
                    },
                  ),
                ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scenarioRow(AppLocalizations l) {
    final scenes = [
      (l.roleplayTravel, TutorMode.roleplay, 'travel'),
      (l.roleplayShopping, TutorMode.roleplay, 'shopping'),
      (l.roleplayInterview, TutorMode.roleplay, 'interview'),
    ];
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
        children: [
          for (final s in scenes)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 7),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _scenario = s.$3;
                    _histories[TutorMode.roleplay] = [
                      TutorMessage(
                        text:
                            '${s.$1}\n${l.rolePlaySubtitle}',
                        fromMe: false,
                      ),
                    ];
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _scenario == s.$3
                        ? Brand.violet.withValues(alpha: 0.16)
                        : Palette.of(context).surface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: _scenario == s.$3
                          ? Brand.violet.withValues(alpha: 0.5)
                          : Palette.of(context).line,
                    ),
                  ),
                  child: Text(
                    s.$1,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: _scenario == s.$3
                          ? Brand.violet
                          : Palette.of(context).ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _UsagePill extends StatelessWidget {
  const _UsagePill({
    required this.used,
    required this.limit,
    required this.onTap,
  });
  final int used;
  final int limit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final remaining = (limit - used).clamp(0, limit);
    final low = remaining <= 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: (low ? Brand.amber : Brand.teal).withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: (low ? Brand.amber : Brand.teal).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 12,
                color: low ? Brand.amber : Brand.teal,
              ),
              const SizedBox(width: 6),
              Text(
                context.l10n.usageLimit(remaining),
                style: TextStyle(
                  color: low ? Brand.amber : (p.isDark ? Brand.mint : Brand.teal),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.info_outline_rounded, size: 11, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF8B6BFF), Color(0xFF4A6BFF)],
                  )
                : null,
            color: selected ? null : p.surface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? Colors.transparent : p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 11)),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : p.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiraAvatar extends StatelessWidget {
  const _MiraAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        gradient: Brand.gradientCool,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text('✨', style: TextStyle(fontSize: 13)),
      ),
    );
  }
}

class _TutorBubble extends StatelessWidget {
  const _TutorBubble({
    required this.message,
    required this.showSuggestions,
    required this.onSuggestion,
    this.onRetry,
  });

  final TutorMessage message;
  final bool showSuggestions;
  final ValueChanged<String> onSuggestion;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final mine = message.fromMe;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!mine) ...[
            const _MiraAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    gradient: mine ? p.heroGradient : null,
                    color: mine
                        ? null
                        : message.isError
                            ? Brand.amber.withValues(alpha: 0.10)
                            : p.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(19),
                      topRight: const Radius.circular(19),
                      bottomLeft: Radius.circular(mine ? 19 : 5),
                      bottomRight: Radius.circular(mine ? 5 : 19),
                    ),
                    border: mine
                        ? null
                        : Border.all(
                            color: message.isError
                                ? Brand.amber.withValues(alpha: 0.3)
                                : p.line,
                          ),
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: mine ? Colors.white : p.ink,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ),
                if (message.translation.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Brand.teal.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Brand.teal.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Text(
                        message.translation,
                        style: TextStyle(
                          color: p.ink.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ),
                if (message.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                      ),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.line),
                      ),
                      child: Text(
                        message.note,
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                if (onRetry != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: TextButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 15),
                      label: Text(l.retry),
                      style: TextButton.styleFrom(
                        foregroundColor: p.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                if (!mine &&
                    showSuggestions &&
                    message.suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final s in message.suggestions)
                        GestureDetector(
                          onTap: () => onSuggestion(s),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: p.line),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: p.secondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (mine) const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _TutorComposer extends StatefulWidget {
  const _TutorComposer({
    required this.controller,
    required this.hint,
    required this.suggestions,
    required this.thinking,
    required this.onSend,
  });

  final TextEditingController controller;
  final String hint;
  final List<String> suggestions;
  final bool thinking;
  final Future<void> Function([String? preset]) onSend;

  @override
  State<_TutorComposer> createState() => _TutorComposerState();
}

class _TutorComposerState extends State<_TutorComposer> {
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.suggestions.isNotEmpty)
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 4),
                    child: Text(
                      l.suggestionsLabel,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final s in widget.suggestions)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: GestureDetector(
                        onTap: () => widget.onSend(s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: p.surfaceAlt,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: p.line),
                          ),
                          child: Text(
                            s,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => widget.onSend(),
                  style: const TextStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                      color: p.muted.withValues(alpha: 0.8),
                      fontSize: 12.5,
                    ),
                    filled: true,
                    fillColor: p.surfaceAlt,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: p.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: p.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: Brand.violet,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.thinking ? null : () => widget.onSend(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: Brand.gradientCool,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Brand.violet.withValues(alpha: 0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.thinking
                        ? Icons.hourglass_top_rounded
                        : Icons.send_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Palette.of(context).muted,
              fontSize: 11.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}
