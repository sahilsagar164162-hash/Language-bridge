import 'dart:math';

import 'package:flutter/material.dart';

enum CefrLevel { a1, a2, b1, b2, c1, c2 }

extension CefrLevelX on CefrLevel {
  String get code => name.toUpperCase();
  int get rank => index;
}

CefrLevel cefrFromCode(String? code) {
  final c = (code ?? 'a2').toLowerCase();
  return CefrLevel.values.firstWhere(
    (e) => e.name == c,
    orElse: () => CefrLevel.a2,
  );
}

class LocalizedText {
  const LocalizedText({required this.en, required this.hi});
  final String en;
  final String hi;

  String resolve(Locale locale) => locale.languageCode == 'hi' ? hi : en;
}

class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.avatar,
    required this.nativeLang,
    required this.learningLang,
    required this.level,
    required this.interests,
    required this.goal,
    required this.timezone,
    this.bio = '',
    this.ageConfirmed = false,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  final String id;
  String name;
  String avatar;
  String nativeLang;
  String learningLang;
  CefrLevel level;
  List<String> interests;
  String goal;
  String timezone;
  String bio;
  bool ageConfirmed;
  final DateTime joinedAt;

  UserProfile copyWith({
    String? name,
    String? avatar,
    String? nativeLang,
    String? learningLang,
    CefrLevel? level,
    List<String>? interests,
    String? goal,
    String? timezone,
    String? bio,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      nativeLang: nativeLang ?? this.nativeLang,
      learningLang: learningLang ?? this.learningLang,
      level: level ?? this.level,
      interests: interests ?? this.interests,
      goal: goal ?? this.goal,
      timezone: timezone ?? this.timezone,
      bio: bio ?? this.bio,
      ageConfirmed: ageConfirmed,
      joinedAt: joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar': avatar,
        'nativeLang': nativeLang,
        'learningLang': learningLang,
        'level': level.name,
        'interests': interests,
        'goal': goal,
        'timezone': timezone,
        'bio': bio,
        'ageConfirmed': ageConfirmed,
        'joinedAt': joinedAt.toIso8601String(),
      };

  static UserProfile fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String? ?? 'u_${Random().nextInt(1 << 30)}',
        name: j['name'] as String? ?? 'Learner',
        avatar: j['avatar'] as String? ?? '🦊',
        nativeLang: j['nativeLang'] as String? ?? 'en',
        learningLang: j['learningLang'] as String? ?? 'hi',
        level: cefrFromCode(j['level'] as String?),
        interests: (j['interests'] as List?)?.cast<String>() ?? const [],
        goal: j['goal'] as String? ?? 'friends',
        timezone: j['timezone'] as String? ?? 'UTC',
        bio: j['bio'] as String? ?? '',
        ageConfirmed: j['ageConfirmed'] as bool? ?? false,
        joinedAt: DateTime.tryParse(j['joinedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class Partner {
  const Partner({
    required this.id,
    required this.name,
    required this.avatar,
    required this.nativeLang,
    required this.learningLang,
    required this.level,
    required this.interests,
    required this.goal,
    required this.timezone,
    required this.online,
    required this.bio,
    required this.activeWindow,
    this.utcOffsetMinutes = 0,
    this.rating = 4.8,
    this.isDemo = true,
  });

  final String id;
  final String name;
  final String avatar;
  final String nativeLang;
  final String learningLang;
  final CefrLevel level;
  final List<String> interests;
  final String goal;
  final String timezone;
  final bool online;
  final String bio;
  final String activeWindow;
  final int utcOffsetMinutes;
  final double rating;
  final bool isDemo;
}

enum ChatMessageKind { text, voice, system, topic, game }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.fromMe,
    required this.createdAt,
    this.kind = ChatMessageKind.text,
    this.translation,
    this.correction,
    this.voiceSeconds = 0,
    this.revealTranslation = false,
  });

  final String id;
  final String text;
  final bool fromMe;
  final DateTime createdAt;
  final ChatMessageKind kind;
  String? translation;
  String? correction;
  int voiceSeconds;
  bool revealTranslation;

  ChatMessage copyWith({
    String? translation,
    String? correction,
    bool? revealTranslation,
  }) =>
      ChatMessage(
        id: id,
        text: text,
        fromMe: fromMe,
        createdAt: createdAt,
        kind: kind,
        translation: translation ?? this.translation,
        correction: correction ?? this.correction,
        voiceSeconds: voiceSeconds,
        revealTranslation: revealTranslation ?? this.revealTranslation,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'fromMe': fromMe,
        'createdAt': createdAt.toIso8601String(),
        'kind': kind.name,
        'translation': translation,
        'correction': correction,
        'voiceSeconds': voiceSeconds,
      };

  static ChatMessage fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String? ?? 'm${Random().nextInt(1 << 30)}',
        text: j['text'] as String? ?? '',
        fromMe: j['fromMe'] as bool? ?? false,
        createdAt:
            DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        kind: ChatMessageKind.values.firstWhere(
          (e) => e.name == j['kind'],
          orElse: () => ChatMessageKind.text,
        ),
        translation: j['translation'] as String?,
        correction: j['correction'] as String?,
        voiceSeconds: j['voiceSeconds'] as int? ?? 0,
      );
}

class ChatThread {
  ChatThread({
    required this.partnerId,
    required this.messages,
    this.mySeconds = 0,
    this.theirSeconds = 0,
    this.timerRunning = false,
    this.myTurn = true,
    DateTime? startedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  final String partnerId;
  final List<ChatMessage> messages;
  int mySeconds;
  int theirSeconds;
  bool timerRunning;
  bool myTurn;
  final DateTime startedAt;

  int get totalSeconds => mySeconds + theirSeconds;

  Map<String, dynamic> toJson() => {
        'partnerId': partnerId,
        'messages': messages.map((m) => m.toJson()).toList(),
        'mySeconds': mySeconds,
        'theirSeconds': theirSeconds,
        'startedAt': startedAt.toIso8601String(),
      };

  static ChatThread fromJson(Map<String, dynamic> j) => ChatThread(
        partnerId: j['partnerId'] as String? ?? '',
        messages: (j['messages'] as List? ?? [])
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
        mySeconds: j['mySeconds'] as int? ?? 0,
        theirSeconds: j['theirSeconds'] as int? ?? 0,
        startedAt:
            DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class TopicCard {
  const TopicCard({
    required this.id,
    required this.emoji,
    required this.color,
    required this.title,
    required this.prompt,
    required this.level,
  });

  final String id;
  final String emoji;
  final Color color;
  final LocalizedText title;
  final LocalizedText prompt;
  final CefrLevel level;
}

class LessonPhrase {
  const LessonPhrase({
    required this.target,
    required this.roman,
    required this.native,
  });
  final String target;
  final String roman;
  final String native;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.level,
    required this.minutes,
    required this.xp,
    required this.phrases,
  });

  final String id;
  final String emoji;
  final LocalizedText title;
  final LocalizedText description;
  final CefrLevel level;
  final int minutes;
  final int xp;
  final List<LessonPhrase> phrases;
}

class Flashcard {
  const Flashcard({
    required this.id,
    required this.front,
    required this.back,
    required this.roman,
    required this.example,
  });
  final String id;
  final String front;
  final String back;
  final String roman;
  final String example;
}

class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.note,
  });
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String note;
}

class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.emoji,
    required this.title,
    required this.requirement,
  });
  final String id;
  final String emoji;
  final LocalizedText title;
  final LocalizedText requirement;
}

enum MatchReason { pair, interests, level, timezone }

class MatchResult {
  const MatchResult({
    required this.partner,
    required this.score,
    required this.reasons,
  });
  final Partner partner;
  final int score;
  final List<MatchReason> reasons;
}

enum TutorMode { conversation, grammar, translate, explain, roleplay }

extension TutorModeX on TutorMode {
  String get apiName => name;
}

class TutorMessage {
  TutorMessage({
    required this.text,
    required this.fromMe,
    this.isError = false,
    this.translation = '',
    this.note = '',
    this.suggestions = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String text;
  final bool fromMe;
  final bool isError;
  final String translation;
  final String note;
  final List<String> suggestions;
  final DateTime createdAt;
}
