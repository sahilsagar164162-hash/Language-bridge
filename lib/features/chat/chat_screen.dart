import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/ai_service.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/languages.dart';
import '../../data/models.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.partnerId});
  final String partnerId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final Set<String> _busy = {};
  bool _timerOpen = true;
  bool _correcting = false;
  int _lastCount = -1;
  bool _wasTyping = false;
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = context.read<AppState>();
  }

  @override
  void dispose() {
    _state.stopTimer();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Partner? get _partner => _state.partnerById(widget.partnerId);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final partner = state.partnerById(widget.partnerId);
    final l = context.l10n;

    if (partner == null) {
      return Scaffold(
        body: Center(
          child: Text(l.noPartnersTitle),
        ),
      );
    }

    final me = state.profile!;
    final thread = state.threadFor(widget.partnerId);
    final isTyping = state.typing.contains(widget.partnerId);
    final blocked = state.blocked.contains(partner.id);

    if (thread.messages.length != _lastCount || isTyping != _wasTyping) {
      _lastCount = thread.messages.length;
      _wasTyping = isTyping;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollDown());
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _ChatHeader(
                partner: partner,
                typing: isTyping,
                onBack: () => Navigator.maybePop(context),
                onAudio: () => _callsSheet(context, l.callAudio),
                onVideo: () => _callsSheet(context, l.callVideo),
                onMenu: () => _menuSheet(partner),
              ),
              _TimerBar(
                open: _timerOpen,
                thread: thread,
                partner: partner,
                me: me,
                onToggleOpen: () => setState(() => _timerOpen = !_timerOpen),
                onToggleRun: () => state.toggleTimer(partner.id),
                onTurn: (mine) => state.setTurn(partner.id, mine),
              ),
              Expanded(
                child: blocked
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: EmptyState(
                            emoji: '🚫',
                            title: l.userBlocked,
                            body: l.blockedUsers,
                            action: GhostButton(
                              label: l.cancel,
                              onPressed: () =>
                                  state.unblockPartner(partner.id),
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        itemCount: thread.messages.length + (isTyping ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i == thread.messages.length) {
                            return _TypingBubble(partner: partner);
                          }
                          final m = thread.messages[i];
                          final prev = i == 0 ? null : thread.messages[i - 1];
                          final showDay = prev == null ||
                              !_sameDay(prev.createdAt, m.createdAt);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (showDay) _DayDivider(date: m.createdAt),
                              _MessageRow(
                                message: m,
                                partner: partner,
                                busy: _busy.contains(m.id),
                                onTranslate: () => _translate(thread, m),
                                onToggleTranslation: () =>
                                    state.toggleTranslation(
                                  partner.id,
                                  m.id,
                                ),
                                onCorrect: m.fromMe
                                    ? () => _correct(thread, m)
                                    : null,
                              ),
                            ],
                          );
                        },
                      ),
              ),
              _Composer(
                partner: partner,
                controller: _input,
                blocked: blocked,
                onSend: _send,
                onVoice: _recordVoice,
                onTopic: () => _topicSheet(partner),
                onGame: () => _gameSheet(partner),
                onRoleplay: () => _rolePlaySheet(partner),
                onCulture: () => _cultureSheet(partner),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sending
  // ---------------------------------------------------------------------------

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) {
      await _recordVoice();
      return;
    }
    if (text.length > AppConfig.maxMessageLength) {
      showToast(context, context.l10n.aiErrorTimeout);
      return;
    }
    if (_looksLikeContact(text)) {
      final ok = await confirmDialog(
        context,
        title: context.l10n.safetyTip1Title,
        body: context.l10n.safetyTip1Body,
        confirmLabel: context.l10n.send,
      );
      if (!ok) return;
    }
    if (!mounted) return;
    _input.clear();
    await context.read<AppState>().sendMessage(widget.partnerId, text);
    _scrollDown();
  }

  bool _looksLikeContact(String text) {
    final email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
    final phone = RegExp(r'(\+?\d[\d\s-]{7,}\d)');
    return email.hasMatch(text) || phone.hasMatch(text);
  }

  void _scrollDown() {
    if (!mounted || !_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  // ---------------------------------------------------------------------------
  // Voice note (demo recording)
  // ---------------------------------------------------------------------------

  Future<void> _recordVoice() async {
    final l = context.l10n;
    final seconds = await showAppSheet<int>(
      context,
      (ctx) => _RecordingSheet(l10n: l),
    );
    if (seconds == null || seconds < 1 || !mounted) return;
    await context.read<AppState>().sendVoiceNote(widget.partnerId, seconds);
    _scrollDown();
  }

  void _callsSheet(BuildContext context, String title) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📞', style: TextStyle(fontSize: 34)),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 8),
            Text(
              l.callsComingSoon,
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.shield_outlined, size: 14, color: Brand.teal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.recordingConsent,
                    style: TextStyle(
                      color: Palette.of(ctx).muted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.close,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu, report, block, clear
  // ---------------------------------------------------------------------------

  void _menuSheet(Partner partner) {
    final l = context.l10n;
    final state = context.read<AppState>();
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: partner.name,
            subtitle: '${languageName(partner.nativeLang)} · ${partner.level.code}',
            emoji: partner.avatar,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
            child: Column(
              children: [
                SettingsTile(
                  icon: Icons.flag_outlined,
                  title: l.report,
                  subtitle: l.reportSubtitle,
                  onTap: () {
                    Navigator.pop(ctx);
                    _reportSheet(partner);
                  },
                ),
                SettingsTile(
                  icon: Icons.block_rounded,
                  title: l.block,
                  subtitle: l.blockBody,
                  danger: true,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final ok = await confirmDialog(
                      context,
                      title: l.blockTitle(partner.name),
                      body: l.blockBody,
                      confirmLabel: l.block,
                      danger: true,
                    );
                    if (ok) {
                      await state.blockPartner(partner.id);
                      if (context.mounted) showToast(context, l.userBlocked);
                    }
                  },
                ),
                SettingsTile(
                  icon: Icons.cleaning_services_outlined,
                  title: l.clearChat,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final ok = await confirmDialog(
                      context,
                      title: l.clearChat,
                      body: l.clearChatConfirm,
                      confirmLabel: l.clearChat,
                      danger: true,
                    );
                    if (ok) {
                      await state.clearChat(partner.id);
                      if (context.mounted) Navigator.maybePop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _reportSheet(Partner partner) {
    final l = context.l10n;
    final state = context.read<AppState>();
    final reasons = [
      l.reportHarassment,
      l.reportSpam,
      l.reportMinor,
      l.reportOther,
    ];
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: l.reportTitle,
            subtitle: l.reportSubtitle,
            emoji: '🚩',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                for (final r in reasons)
                  SettingsTile(
                    icon: Icons.circle_outlined,
                    title: r,
                    onTap: () async {
                      await state.reportPartner(partner.id, r);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (context.mounted) showToast(context, l.reportSent);
                    },
                  ),
                const SizedBox(height: 6),
                Text(
                  l.reportBlockNote,
                  style: TextStyle(
                    color: Palette.of(ctx).muted,
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AI: disclosure, translate, correct
  // ---------------------------------------------------------------------------

  Future<bool> _ensureDisclosure() async {
    final state = context.read<AppState>();
    if (state.aiDisclosureSeen) return true;
    final l = context.l10n;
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
              _NoticeRow(
                icon: Icons.lock_outline_rounded,
                text: l.aiPrivacyBody,
                color: Brand.coral,
              ),
              const SizedBox(height: 8),
              _NoticeRow(
                icon: Icons.smart_toy_outlined,
                text: l.aiNotHumanBody,
                color: Brand.violet,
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
    if (ok == true) {
      await state.markAiDisclosureSeen();
      return true;
    }
    return false;
  }

  Future<void> _translate(ChatThread thread, ChatMessage m) async {
    if (_busy.contains(m.id)) return;
    if (!await _ensureDisclosure()) return;
    final state = context.read<AppState>();
    final me = state.profile!;
    final partner = _partner!;
    final target = m.fromMe ? partner.nativeLang : me.nativeLang;
    setState(() => _busy.add(m.id));

    try {
      final reply = await state.ai.chat(
        userId: me.id,
        mode: TutorMode.translate,
        nativeLang: me.nativeLang,
        learningLang: me.learningLang,
        level: me.level,
        messages: [
          TutorMessage(text: m.text, fromMe: true),
        ],
      );
      final translation = reply.translation.isNotEmpty ? reply.translation : reply.text;
      if (translation.isEmpty) {
        throw AiException(context.l10n.aiErrorGeneric);
      }
      await state.addTranslation(partner.id, m.id, translation);
      await state.noteAiUsage(
        used: reply.remaining >= 0 ? reply.limit - reply.remaining : null,
        limit: reply.limit >= 0 ? reply.limit : null,
      );
    } on AiLimitException catch (e) {
      if (mounted) _showLimit(e);
    } on AiOfflineException {
      final offline = miniTranslate(m.text, target);
      if (offline != null) {
        await state.addTranslation(partner.id, m.id, offline);
      } else if (mounted) {
        _showOffline();
      }
    } catch (_) {
      if (mounted) _showAiError();
    } finally {
      if (mounted) setState(() => _busy.remove(m.id));
    }
  }

  Future<void> _correct(ChatThread thread, ChatMessage m) async {
    if (_correcting) return;
    if (!await _ensureDisclosure()) return;
    final state = context.read<AppState>();
    final me = state.profile!;
    setState(() => _correcting = true);
    try {
      final reply = await state.ai.chat(
        userId: me.id,
        mode: TutorMode.grammar,
        nativeLang: me.nativeLang,
        learningLang: me.learningLang,
        level: me.level,
        messages: [
          TutorMessage(text: m.text, fromMe: true),
        ],
      );
      if (!mounted) return;
      await state.noteAiUsage(
        used: reply.remaining >= 0 ? reply.limit - reply.remaining : null,
        limit: reply.limit >= 0 ? reply.limit : null,
      );
      if (mounted) _showCorrection(reply);
    } on AiLimitException catch (e) {
      if (mounted) _showLimit(e);
    } on AiOfflineException {
      if (mounted) _showOffline();
    } catch (_) {
      if (mounted) _showAiError();
    } finally {
      if (mounted) setState(() => _correcting = false);
    }
  }

  void _showCorrection(AiReply reply) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.correctionLabel,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Brand.teal.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Brand.teal.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  reply.text,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
              if (reply.note.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  reply.note,
                  style: TextStyle(
                    color: Palette.of(ctx).muted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              GradientButton(
                label: l.understood,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLimit(AiLimitException e) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🌙', style: TextStyle(fontSize: 34)),
            const SizedBox(height: 8),
            Text(
              l.dailyLimitReached,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 8),
            Text(
              l.dailyLimitBody,
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.resetTomorrow,
              style: const TextStyle(
                color: Brand.coral,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.ok,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _showOffline() {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.aiOfflineTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 8),
            Text(
              l.aiOfflineBody,
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.aiSettingsHint(AppConfig.aiBaseUrl),
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.close,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _showAiError() {
    showToast(context, context.l10n.aiErrorGeneric);
  }

  // ---------------------------------------------------------------------------
  // Topic / game / role-play sheets
  // ---------------------------------------------------------------------------

  void _usePrompt(Partner partner, String prompt, String label) {
    final state = context.read<AppState>();
    state.setTopic(partner.id, prompt);
    state.addSystemMessage(partner.id, prompt, kind: ChatMessageKind.topic);
    Navigator.maybePop(context);
    showToast(context, label);
  }

  void _topicSheet(Partner partner) {
    final l = context.l10n;
    final locale = context.locale;
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: l.topicCardsTitle,
            subtitle: l.rolePlaySubtitle,
            emoji: '🃏',
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              children: [
                ...kTopicCards.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: SoftCard(
                      radius: 18,
                      padding: const EdgeInsets.all(13),
                      child: Row(
                        children: [
                          Text(t.emoji, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title.resolve(locale),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  t.prompt.resolve(locale),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Palette.of(ctx).muted,
                                    fontSize: 11,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _usePrompt(
                              partner,
                              t.prompt.resolve(locale),
                              forLabel(ctx, t, locale),
                            ),
                            icon: const Icon(
                              Icons.send_rounded,
                              size: 18,
                              color: Brand.coral,
                            ),
                          ),
                        ],
                      ),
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

  String forLabel(BuildContext ctx, TopicCard t, Locale locale) =>
      t.title.resolve(locale);

  void _rolePlaySheet(Partner partner) {
    final l = context.l10n;
    final scenes = [
      (l.roleplayTravel, '✈️', 'You are at the airport check-in. Ask about your flight, baggage and gate.'),
      (l.roleplayShopping, '🛍️', 'You are at a busy market. Ask for prices, sizes and try to bargain.'),
      (l.roleplayInterview, '💼', 'You are in a friendly job interview. Introduce yourself and talk about your strengths.'),
    ];
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: l.rolePlayTitle,
            subtitle: l.rolePlaySubtitle,
            emoji: '🎭',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              children: [
                for (final s in scenes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: SoftCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      onTap: () => _usePrompt(
                        partner,
                        '${s.$2} ${s.$3}',
                        s.$1,
                      ),
                      child: Row(
                        children: [
                          Text(s.$2, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Palette.of(ctx).muted,
                          ),
                        ],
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

  void _gameSheet(Partner partner) {
    final l = context.l10n;
    final word = randomFrom(kWordGameWords);
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.wordGameTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 4),
            Text(
              l.wordGameSubtitle,
              style: TextStyle(color: Palette.of(ctx).muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: Brand.gradientCool,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    l.thinkOfWord,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '“$word”',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.guessPrompt(languageName(partner.nativeLang)),
              style: TextStyle(
                color: Palette.of(ctx).ink.withValues(alpha: 0.8),
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    label: l.newWord,
                    height: 48,
                    onPressed: () {
                      Navigator.pop(ctx);
                      _gameSheet(partner);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: GradientButton(
                    label: l.send,
                    height: 48,
                    onPressed: () => _usePrompt(
                      partner,
                      '🎲 ${l.wordGameTitle}: $word',
                      l.wordGameTitle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _cultureSheet(Partner partner) {
    final l = context.l10n;
    final locale = context.locale;
    final card = kTopicCards.firstWhere((t) => t.id == 'culture');
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🎭', style: TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              l.cultureTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 6),
            Text(
              card.prompt.resolve(locale),
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.send,
              onPressed: () => _usePrompt(
                partner,
                card.prompt.resolve(locale),
                l.cultureTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.partner,
    required this.typing,
    required this.onBack,
    required this.onAudio,
    required this.onVideo,
    required this.onMenu,
  });

  final Partner partner;
  final bool typing;
  final VoidCallback onBack;
  final VoidCallback onAudio;
  final VoidCallback onVideo;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      child: Row(
        children: [
          RoundIconButton(
            icon: Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            onPressed: onBack,
            background: p.surface.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 9),
          AvatarBubble(
            emoji: partner.avatar,
            seed: partner.id,
            size: 40,
            online: partner.online,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  partner.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  typing
                      ? l.typing
                      : partner.online
                          ? l.online
                          : l.offline,
                  style: TextStyle(
                    color: typing || partner.online ? Brand.teal : p.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.call_rounded,
            size: 38,
            onPressed: onAudio,
            background: p.surface.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 5),
          RoundIconButton(
            icon: Icons.videocam_rounded,
            size: 38,
            onPressed: onVideo,
            background: p.surface.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 5),
          RoundIconButton(
            icon: Icons.more_horiz_rounded,
            size: 38,
            onPressed: onMenu,
            background: p.surface.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Speaking timer
// ---------------------------------------------------------------------------

class _TimerBar extends StatelessWidget {
  const _TimerBar({
    required this.open,
    required this.thread,
    required this.partner,
    required this.me,
    required this.onToggleOpen,
    required this.onToggleRun,
    required this.onTurn,
  });

  final bool open;
  final ChatThread thread;
  final Partner partner;
  final UserProfile me;
  final VoidCallback onToggleOpen;
  final VoidCallback onToggleRun;
  final ValueChanged<bool> onTurn;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final running = context.watch<AppState>().isTimerRunning(partner.id);
    final total = thread.mySeconds + thread.theirSeconds;
    final frac = total == 0 ? 0.5 : thread.mySeconds / total;
    final balanced = total > 20 && (frac - 0.5).abs() < 0.15;

    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: EdgeInsets.fromLTRB(14, 8, 12, open ? 12 : 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: onToggleOpen,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: p.primary),
                  const SizedBox(width: 7),
                  Text(
                    l.timerTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _mmss(total),
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (balanced)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Pill(text: l.splitEven, dense: true),
                    ),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 19,
                    color: p.muted,
                  ),
                ],
              ),
            ),
            if (open) ...[
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      Expanded(
                        flex: math.max(1, (frac * 1000).round()),
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: Brand.gradientWarm,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: math.max(1, ((1 - frac) * 1000).round()),
                        child: Container(color: Brand.violet.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.myTurnLabel(languageName(me.nativeLang))} · ${_mmss(thread.mySeconds)}',
                      style: const TextStyle(
                        color: Brand.coral,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${l.theirTurnLabel(languageName(partner.nativeLang))} · ${_mmss(thread.theirSeconds)}',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: p.secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  GestureDetector(
                    onTap: onToggleRun,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: running ? null : p.heroGradient,
                        color: running ? p.surfaceAlt : null,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.line),
                      ),
                      child: Icon(
                        running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 19,
                        color: running ? p.ink : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _TurnPill(
                      label: l.startTimer,
                      selected: thread.myTurn,
                      onTap: () => onTurn(true),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _TurnPill(
                      label: l.theirTurnLabel(languageName(partner.nativeLang)),
                      selected: !thread.myTurn,
                      onTap: () => onTurn(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.timerSubtitle,
                style: TextStyle(color: p.muted, fontSize: 9.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TurnPill extends StatelessWidget {
  const _TurnPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? p.primary.withValues(alpha: 0.13) : p.surfaceAlt,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? p.primary.withValues(alpha: 0.35) : p.line,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: selected ? p.primary : p.muted,
          ),
        ),
      ),
    );
  }
}

String _mmss(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Message rendering
// ---------------------------------------------------------------------------

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.message,
    required this.partner,
    required this.busy,
    required this.onTranslate,
    required this.onToggleTranslation,
    this.onCorrect,
  });

  final ChatMessage message;
  final Partner partner;
  final bool busy;
  final VoidCallback onTranslate;
  final VoidCallback onToggleTranslation;
  final VoidCallback? onCorrect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (message.kind == ChatMessageKind.system ||
        message.kind == ChatMessageKind.topic ||
        message.kind == ChatMessageKind.game) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Icon(
              message.kind == ChatMessageKind.topic
                  ? Icons.style_rounded
                  : Icons.auto_awesome_rounded,
              size: 15,
              color: p.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message.text,
                style: TextStyle(
                  color: p.ink.withValues(alpha: 0.85),
                  fontSize: 11.8,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final mine = message.fromMe;
    final bubbleColor = mine ? null : p.surface;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(mine ? 20 : 6),
      bottomRight: Radius.circular(mine ? 6 : 20),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                mine ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: mine ? p.heroGradient : null,
                    color: bubbleColor,
                    borderRadius: radius,
                    border: mine ? null : Border.all(color: p.line),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: p.isDark ? 0.22 : 0.04,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: message.kind == ChatMessageKind.voice
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_arrow_rounded,
                              color: mine ? Colors.white : p.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            WaveBars(
                              bars: 14,
                              height: 18,
                              color: mine ? Colors.white : p.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _mmss(message.voiceSeconds),
                              style: TextStyle(
                                color: mine
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : p.muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          message.text,
                          style: TextStyle(
                            color: mine ? Colors.white : p.ink,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _timeLabel(message.createdAt),
                style: TextStyle(color: p.muted, fontSize: 9),
              ),
              if (message.translation != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onToggleTranslation,
                  child: Text(
                    message.revealTranslation
                        ? context.l10n.close
                        : context.l10n.translationLabel,
                    style: TextStyle(
                      color: p.primary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ] else if (!mine || onCorrect != null) ...[
                const SizedBox(width: 8),
                if (!mine)
                  GestureDetector(
                    onTap: busy ? null : onTranslate,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (busy)
                          SizedBox(
                            width: 9,
                            height: 9,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.4,
                              color: p.primary,
                            ),
                          )
                        else
                          Icon(
                            Icons.translate_rounded,
                            size: 11,
                            color: p.primary,
                          ),
                        const SizedBox(width: 3),
                        Text(
                          busy
                              ? context.l10n.translating
                              : context.l10n.translate,
                          style: TextStyle(
                            color: p.primary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (onCorrect != null)
                  GestureDetector(
                    onTap: onCorrect,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!mine) const SizedBox(width: 10),
                        Icon(
                          Icons.spellcheck_rounded,
                          size: 11,
                          color: p.secondary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          context.l10n.correctSentence,
                          style: TextStyle(
                            color: p.secondary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
          if (message.translation != null && message.revealTranslation)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.line),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.translate_rounded,
                      size: 12,
                      color: Brand.teal,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        message.translation!,
                        style: TextStyle(
                          color: p.ink.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (message.correction != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.8,
                ),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Brand.amber.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Brand.amber.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 13,
                      color: Brand.amber,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        message.correction!,
                        style: TextStyle(
                          color: p.ink.withValues(alpha: 0.85),
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final now = DateTime.now();
    final today = _sameDay(now, date);
    final yesterday = _sameDay(now.subtract(const Duration(days: 1)), date);
    final label = today
        ? l.today
        : yesterday
            ? 'Yesterday'
            : '${date.day}/${date.month}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: p.surfaceAlt,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: p.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: p.muted,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.partner});
  final Partner partner;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          AvatarBubble(emoji: partner.avatar, seed: partner.id, size: 26),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(5),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: p.line),
            ),
            child: const TypingDots(),
          ),
        ],
      ),
    );
  }
}

String _timeLabel(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// ---------------------------------------------------------------------------
// Composer
// ---------------------------------------------------------------------------

class _Composer extends StatelessWidget {
  const _Composer({
    required this.partner,
    required this.controller,
    required this.blocked,
    required this.onSend,
    required this.onVoice,
    required this.onTopic,
    required this.onGame,
    required this.onRoleplay,
    required this.onCulture,
  });

  final Partner partner;
  final TextEditingController controller;
  final bool blocked;
  final Future<void> Function() onSend;
  final Future<void> Function() onVoice;
  final VoidCallback onTopic;
  final VoidCallback onGame;
  final VoidCallback onRoleplay;
  final VoidCallback onCulture;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _ToolChip(emoji: '🃏', label: l.topicCardsTitle, onTap: onTopic),
                _ToolChip(emoji: '🎭', label: l.rolePlayTitle, onTap: onRoleplay),
                _ToolChip(emoji: '🎲', label: l.wordGameTitle, onTap: onGame),
                _ToolChip(emoji: '🌏', label: l.cultureTitle, onTap: onCulture),
              ],
            ),
          ),
          if (blocked)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Text(
                l.userBlocked,
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RoundIconButton(
                    icon: Icons.mic_rounded,
                    size: 42,
                    background: p.surfaceAlt,
                    onPressed: onVoice,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => onSend(),
                      style: const TextStyle(fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: l.chatInputHint(languageName(partner.nativeLang)),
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
                            color: Brand.coral,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  GestureDetector(
                    onTap: () => onSend(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: p.heroGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 19,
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
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: p.surfaceAlt,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recording sheet (simulated)
// ---------------------------------------------------------------------------

class _RecordingSheet extends StatefulWidget {
  const _RecordingSheet({required this.l10n});
  final AppLocalizations l10n;

  @override
  State<_RecordingSheet> createState() => _RecordingSheetState();
}

class _RecordingSheetState extends State<_RecordingSheet> {
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds >= 60) {
        _stop();
      } else {
        setState(() => _seconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    Navigator.pop(context, math.max(1, _seconds));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = widget.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                l.voiceNoteTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontSize: 20),
              ),
              const Spacer(),
              Text(
                _mmss(_seconds),
                style: TextStyle(
                  color: p.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          WaveBars(bars: 24, height: 46, color: Brand.coral),
          const SizedBox(height: 14),
          Text(
            l.recordingHint,
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            l.voiceDemoNote,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 10, height: 1.4),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: l.tapToStop,
            icon: Icons.stop_rounded,
            onPressed: _stop,
          ),
        ],
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.icon,
    required this.text,
    required this.color,
  });
  final IconData icon;
  final String text;
  final Color color;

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
