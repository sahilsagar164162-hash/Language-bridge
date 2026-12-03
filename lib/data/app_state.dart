import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import 'ai_service.dart';
import 'demo_data.dart';
import 'match_engine.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  AppState({AiService? ai}) : ai = ai ?? AiService();

  final AiService ai;

  static const _kProfile = 'bb_profile';
  static const _kThreads = 'bb_threads';
  static const _kXp = 'bb_xp';
  static const _kStreak = 'bb_streak';
  static const _kLastActive = 'bb_last_active';
  static const _kBadges = 'bb_badges';
  static const _kOnboarded = 'bb_onboarded';
  static const _kTheme = 'bb_theme';
  static const _kLocale = 'bb_locale';
  static const _kDisclosure = 'bb_ai_disclosure';
  static const _kBlocked = 'bb_blocked';
  static const _kReports = 'bb_reports';
  static const _kLessons = 'bb_lessons';
  static const _kAiUsed = 'bb_ai_used';
  static const _kAiLimit = 'bb_ai_limit';
  static const _kAiChatted = 'bb_ai_chatted';

  SharedPreferences? _prefs;

  UserProfile? profile;
  List<Partner> partners = [];
  List<ChatThread> threads = [];
  int xp = 0;
  int streak = 0;
  int aiUsed = 0;
  int aiLimit = 10;
  bool onboarded = false;
  bool aiDisclosureSeen = false;
  bool aiChatted = false;
  ThemeMode themeMode = ThemeMode.system;
  String localeCode = 'system';
  Set<String> blocked = {};
  Set<String> completedLessons = {};
  List<String> earnedBadges = [];
  List<Map<String, dynamic>> reports = [];
  final Set<String> typing = {};
  final Set<String> translating = {};
  final Map<String, String> _lastTopics = {};
  final List<String> _newBadges = [];

  DateTime? lastActive;
  Timer? _ticker;
  String? _timerThreadId;

  bool get isReady => profile != null;

  Locale? get locale {
    if (localeCode == 'system') return null;
    return Locale(localeCode);
  }

  static Future<AppState> load({AiService? ai}) async {
    final s = AppState(ai: ai);
    await s._restore();
    return s;
  }

  Future<void> _restore() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    onboarded = p.getBool(_kOnboarded) ?? false;
    xp = p.getInt(_kXp) ?? 0;
    streak = p.getInt(_kStreak) ?? 0;
    aiUsed = p.getInt(_kAiUsed) ?? 0;
    aiLimit = p.getInt(_kAiLimit) ?? 10;
    aiDisclosureSeen = p.getBool(_kDisclosure) ?? false;
    aiChatted = p.getBool(_kAiChatted) ?? false;
    completedLessons = (p.getStringList(_kLessons) ?? []).toSet();
    earnedBadges = p.getStringList(_kBadges) ?? [];
    blocked = (p.getStringList(_kBlocked) ?? []).toSet();
    themeMode = _themeFrom(p.getString(_kTheme));
    localeCode = p.getString(_kLocale) ?? 'system';
    lastActive = DateTime.tryParse(p.getString(_kLastActive) ?? '');

    final profileRaw = p.getString(_kProfile);
    if (profileRaw != null) {
      try {
        profile = UserProfile.fromJson(
          jsonDecode(profileRaw) as Map<String, dynamic>,
        );
      } catch (_) {
        profile = null;
      }
    }

    final threadsRaw = p.getString(_kThreads);
    if (threadsRaw != null) {
      try {
        threads = (jsonDecode(threadsRaw) as List)
            .map((e) => ChatThread.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        threads = [];
      }
    }

    final reportsRaw = p.getString(_kReports);
    if (reportsRaw != null) {
      try {
        reports = (jsonDecode(reportsRaw) as List).cast<Map<String, dynamic>>();
      } catch (_) {
        reports = [];
      }
    }

    if (profile != null) {
      partners = generatePartners(profile!);
      onboarded = true;
      _ensureStreak();
    }
  }

  // -------------------------------------------------------------------------
  // Onboarding & profile
  // -------------------------------------------------------------------------

  Future<void> completeOnboarding({
    required String name,
    required String avatar,
    required String nativeLang,
    required String learningLang,
    required CefrLevel level,
    required List<String> interests,
    required String goal,
    required String timezone,
    String bio = '',
  }) async {
    profile = UserProfile(
      id: 'u_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
      name: name.trim().isEmpty ? 'Learner' : name.trim(),
      avatar: avatar,
      nativeLang: nativeLang,
      learningLang: learningLang,
      level: level,
      interests: interests,
      goal: goal,
      timezone: timezone,
      bio: bio,
      ageConfirmed: true,
    );
    partners = generatePartners(profile!);
    onboarded = true;
    streak = 1;
    xp = 5;
    lastActive = DateTime.now();
    _unlock('b_first_lesson_only_after_lesson');
    await _saveProfile();
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? avatar,
    String? nativeLang,
    String? learningLang,
    CefrLevel? level,
    List<String>? interests,
    String? goal,
    String? timezone,
    String? bio,
  }) async {
    if (profile == null) return;
    profile = profile!.copyWith(
      name: name,
      avatar: avatar,
      nativeLang: nativeLang,
      learningLang: learningLang,
      level: level,
      interests: interests,
      goal: goal,
      timezone: timezone,
      bio: bio,
    );
    partners = generatePartners(profile!);
    await _saveProfile();
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Settings
  // -------------------------------------------------------------------------

  Future<void> setTheme(ThemeMode mode) async {
    themeMode = mode;
    await _prefs?.setString(_kTheme, mode.name);
    notifyListeners();
  }

  Future<void> setLocale(String code) async {
    localeCode = code;
    await _prefs?.setString(_kLocale, code);
    notifyListeners();
  }

  Future<void> markAiDisclosureSeen() async {
    aiDisclosureSeen = true;
    await _prefs?.setBool(_kDisclosure, true);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Matching
  // -------------------------------------------------------------------------

  List<MatchResult> ranked([MatchFilters filters = const MatchFilters()]) {
    final me = profile;
    if (me == null) return const [];
    final visible = partners.where((p) => !blocked.contains(p.id)).toList();
    return rankPartners(me, visible, filters: filters);
  }

  Partner? partnerById(String id) {
    for (final p in partners) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Partner> get onlinePartners =>
      partners.where((p) => p.online && !blocked.contains(p.id)).toList();

  // -------------------------------------------------------------------------
  // Chat
  // -------------------------------------------------------------------------

  ChatThread threadFor(String partnerId) {
    for (final t in threads) {
      if (t.partnerId == partnerId) return t;
    }
    final t = ChatThread(partnerId: partnerId, messages: []);
    threads.add(t);
    return t;
  }

  ChatThread? existingThread(String partnerId) {
    for (final t in threads) {
      if (t.partnerId == partnerId) return t;
    }
    return null;
  }

  void setTopic(String partnerId, String topic) {
    _lastTopics[partnerId] = topic;
  }

  Future<void> sendMessage(
    String partnerId,
    String text, {
    ChatMessageKind kind = ChatMessageKind.text,
    int voiceSeconds = 0,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && kind != ChatMessageKind.voice) return;
    final thread = threadFor(partnerId);
    thread.messages.add(
      ChatMessage(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        text: trimmed,
        fromMe: true,
        kind: kind,
        voiceSeconds: voiceSeconds,
        createdAt: DateTime.now(),
      ),
    );
    await addXp(1, save: false);
    _unlock('b_match');
    await _saveThreads();
    notifyListeners();

    final partner = partnerById(partnerId);
    if (partner != null && partner.isDemo) {
      _scheduleDemoReply(partnerId);
    }
  }

  Future<void> addSystemMessage(
    String partnerId,
    String text, {
    ChatMessageKind kind = ChatMessageKind.system,
  }) async {
    final thread = threadFor(partnerId);
    thread.messages.add(
      ChatMessage(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        fromMe: false,
        kind: kind,
        createdAt: DateTime.now(),
      ),
    );
    await _saveThreads();
    notifyListeners();
  }

  void _scheduleDemoReply(String partnerId) {
    typing.add(partnerId);
    notifyListeners();
    Timer(const Duration(milliseconds: 1400), () async {
      final partner = partnerById(partnerId);
      if (partner == null || blocked.contains(partnerId)) {
        typing.remove(partnerId);
        notifyListeners();
        return;
      }
      final thread = threadFor(partnerId);
      final theirTurns =
          thread.messages.where((m) => !m.fromMe).length;
      final lastMine = thread.messages
          .lastWhere((m) => m.fromMe, orElse: () => thread.messages.last)
          .text;
      final reply = demoReplyFor(
        learningLang: partner.nativeLang,
        turn: theirTurns,
        lastUserMessage: lastMine,
        topic: _lastTopics[partnerId],
      );
      thread.messages.add(
        ChatMessage(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          text: reply.text,
          fromMe: false,
          correction: reply.correction,
          createdAt: DateTime.now(),
        ),
      );
      typing.remove(partnerId);
      await _saveThreads();
      notifyListeners();
    });
  }

  Future<void> sendVoiceNote(String partnerId, int seconds) async {
    await sendMessage(
      partnerId,
      '',
      kind: ChatMessageKind.voice,
      voiceSeconds: seconds,
    );
  }

  Future<void> addTranslation(
    String partnerId,
    String messageId,
    String translation,
  ) async {
    final thread = threadFor(partnerId);
    final i = thread.messages.indexWhere((m) => m.id == messageId);
    if (i == -1) return;
    thread.messages[i] = thread.messages[i].copyWith(
      translation: translation,
      revealTranslation: true,
    );
    await _saveThreads();
    notifyListeners();
  }

  Future<void> toggleTranslation(String partnerId, String messageId) async {
    final thread = threadFor(partnerId);
    final i = thread.messages.indexWhere((m) => m.id == messageId);
    if (i == -1) return;
    final m = thread.messages[i];
    if (m.translation == null) return;
    thread.messages[i] = m.copyWith(revealTranslation: !m.revealTranslation);
    notifyListeners();
  }

  Future<void> clearChat(String partnerId) async {
    threads.removeWhere((t) => t.partnerId == partnerId);
    await _saveThreads();
    notifyListeners();
  }

  Future<void> blockPartner(String partnerId) async {
    blocked.add(partnerId);
    await _prefs?.setStringList(_kBlocked, blocked.toList());
    notifyListeners();
  }

  Future<void> unblockPartner(String partnerId) async {
    blocked.remove(partnerId);
    await _prefs?.setStringList(_kBlocked, blocked.toList());
    notifyListeners();
  }

  Future<void> reportPartner(String partnerId, String reason) async {
    reports.add({
      'partnerId': partnerId,
      'reason': reason,
      'at': DateTime.now().toIso8601String(),
    });
    await _prefs?.setString(_kReports, jsonEncode(reports));
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Speaking timer (split evenly between both languages)
  // -------------------------------------------------------------------------

  bool isTimerRunning(String partnerId) =>
      _ticker != null && _timerThreadId == partnerId;

  Future<void> toggleTimer(String partnerId) async {
    if (_timerThreadId == partnerId) {
      stopTimer();
      return;
    }
    stopTimer();
    final thread = threadFor(partnerId);
    thread.timerRunning = true;
    _timerThreadId = partnerId;
    var ticks = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final t = existingThread(partnerId);
      if (t == null) return;
      if (t.myTurn) {
        t.mySeconds++;
      } else {
        t.theirSeconds++;
      }
      ticks++;
      notifyListeners();
      if (ticks % 15 == 0) _saveThreads();
    });
    notifyListeners();
  }

  void stopTimer() {
    _ticker?.cancel();
    _ticker = null;
    final id = _timerThreadId;
    _timerThreadId = null;
    if (id != null) {
      final t = existingThread(id);
      if (t != null) t.timerRunning = false;
      _saveThreads();
      notifyListeners();
    }
  }

  void setTurn(String partnerId, bool mine) {
    final t = threadFor(partnerId);
    t.myTurn = mine;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // XP, streak, badges, learning
  // -------------------------------------------------------------------------

  int get level => (xp ~/ 100) + 1;
  int get xpIntoLevel => xp % 100;

  Future<void> addXp(int amount, {bool save = true}) async {
    xp += amount;
    _unlock('b_xp100', condition: xp >= 100);
    if (save) await _saveAll();
    notifyListeners();
  }

  Future<void> markLessonComplete(Lesson lesson) async {
    completedLessons.add(lesson.id);
    xp += lesson.xp;
    _unlock('b_first_lesson');
    _unlock('b_xp100', condition: xp >= 100);
    await _prefs?.setStringList(_kLessons, completedLessons.toList());
    await _saveAll();
    notifyListeners();
  }

  Future<void> quizFinished(int correct, int total) async {
    xp += correct * 5;
    _unlock('b_xp100', condition: xp >= 100);
    await _saveAll();
    notifyListeners();
  }

  Future<void> pronunciationDone() async {
    xp += 5;
    await _saveAll();
    notifyListeners();
  }

  Future<void> markAiChat() async {
    aiChatted = true;
    _unlock('b_ai');
    await _prefs?.setBool(_kAiChatted, true);
    notifyListeners();
  }

  bool hasBadge(String id) => earnedBadges.contains(id);

  void _unlock(String id, {bool condition = true}) {
    if (!condition || earnedBadges.contains(id)) return;
    // Ignore internal sentinel ids.
    if (id.endsWith('_only_after_lesson')) return;
    if (!kBadges.any((b) => b.id == id)) return;
    earnedBadges.add(id);
    _newBadges.add(id);
    _prefs?.setStringList(_kBadges, earnedBadges);
  }

  List<BadgeDef> takeNewBadges() {
    final list = kBadges.where((b) => _newBadges.contains(b.id)).toList();
    _newBadges.clear();
    return list;
  }

  void _ensureStreak() {
    final now = DateTime.now();
    final today = _dayKey(now);
    final last = lastActive == null ? null : _dayKey(lastActive!);
    if (last == today) return;
    if (last == _dayKey(now.subtract(const Duration(days: 1)))) {
      streak += 1;
    } else {
      streak = 1;
    }
    lastActive = now;
    xp += 5;
    _unlock('b_streak3', condition: streak >= 3);
    _unlock('b_xp100', condition: xp >= 100);
    _saveAll();
  }

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  // -------------------------------------------------------------------------
  // AI usage (server is the source of truth; local copy for UI)
  // -------------------------------------------------------------------------

  Future<void> refreshAiUsage() async {
    final me = profile;
    if (me == null) return;
    final usage = await ai.usage(me.id);
    if (usage != null) {
      aiUsed = usage.used;
      aiLimit = usage.limit;
      await _prefs?.setInt(_kAiUsed, aiUsed);
      await _prefs?.setInt(_kAiLimit, aiLimit);
      notifyListeners();
    }
  }

  Future<void> noteAiUsage({int? used, int? limit}) async {
    if (used != null) aiUsed = used;
    if (limit != null) aiLimit = limit;
    await _prefs?.setInt(_kAiUsed, aiUsed);
    await _prefs?.setInt(_kAiLimit, aiLimit);
    notifyListeners();
  }

  String get aiBaseUrl => AppConfig.aiBaseUrl;

  // -------------------------------------------------------------------------
  // Account deletion
  // -------------------------------------------------------------------------

  Future<void> resetDemo() async {
    stopTimer();
    threads = [];
    xp = 0;
    streak = 1;
    earnedBadges = [];
    completedLessons = {};
    blocked = {};
    reports = [];
    aiUsed = 0;
    aiLimit = 10;
    aiChatted = false;
    lastActive = DateTime.now();
    await _prefs?.clear();
    onboarded = profile != null;
    await _saveProfile();
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    stopTimer();
    _ticker?.cancel();
    _ticker = null;
    await _prefs?.clear();
    profile = null;
    partners = [];
    threads = [];
    xp = 0;
    streak = 0;
    onboarded = false;
    aiUsed = 0;
    aiLimit = 10;
    earnedBadges = [];
    completedLessons = {};
    blocked = {};
    reports = [];
    aiDisclosureSeen = false;
    aiChatted = false;
    localeCode = 'system';
    themeMode = ThemeMode.system;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Persistence
  // -------------------------------------------------------------------------

  ThemeMode _themeFrom(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> _saveProfile() async {
    final me = profile;
    if (me == null) return;
    await _prefs?.setString(_kProfile, jsonEncode(me.toJson()));
    await _prefs?.setBool(_kOnboarded, true);
  }

  Future<void> _saveThreads() async {
    await _prefs?.setString(
      _kThreads,
      jsonEncode(threads.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> _saveAll() async {
    final p = _prefs;
    if (p == null) return;
    await _saveProfile();
    await _saveThreads();
    await p.setInt(_kXp, xp);
    await p.setInt(_kStreak, streak);
    await p.setString(_kLastActive, DateTime.now().toIso8601String());
    await p.setStringList(_kBadges, earnedBadges);
    await p.setString(_kTheme, themeMode.name);
    await p.setString(_kLocale, localeCode);
    await p.setStringList(_kLessons, completedLessons.toList());
    await p.setInt(_kAiUsed, aiUsed);
    await p.setInt(_kAiLimit, aiLimit);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
