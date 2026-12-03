import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'models.dart';

class AiLimitException implements Exception {
  AiLimitException(this.message, {this.used = 0, this.limit = 0, this.global = false});
  final String message;
  final int used;
  final int limit;
  final bool global;
}

class AiOfflineException implements Exception {
  AiOfflineException(this.message);
  final String message;
}

class AiException implements Exception {
  AiException(this.message, {this.code = 'ai_error'});
  final String message;
  final String code;
}

class AiReply {
  const AiReply({
    required this.text,
    this.translation = '',
    this.note = '',
    this.suggestions = const [],
    this.remaining = -1,
    this.limit = -1,
    this.model = '',
  });

  final String text;
  final String translation;
  final String note;
  final List<String> suggestions;
  final int remaining;
  final int limit;
  final String model;
}

class AiUsage {
  const AiUsage({required this.used, required this.limit});
  final int used;
  final int limit;
  int get remaining => (limit - used).clamp(0, limit);
}

/// Talks to OUR backend only. The app never sees a Gemini key.
class AiService {
  AiService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.aiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  String get baseUrl => _baseUrl;

  Map<String, String> get _headers => {
        'content-type': 'application/json',
        if (AppConfig.aiAppSecret.isNotEmpty)
          'x-app-secret': AppConfig.aiAppSecret,
      };

  Future<AiReply> chat({
    required String userId,
    required TutorMode mode,
    required List<TutorMessage> messages,
    required String nativeLang,
    required String learningLang,
    required CefrLevel level,
    String? topic,
    String? scenario,
  }) async {
    final payload = {
      'mode': mode.apiName,
      'nativeLang': nativeLang,
      'learningLang': learningLang,
      'level': level.code,
      if (topic != null) 'topic': topic,
      if (scenario != null) 'scenario': scenario,
      'messages': messages
          .map((m) => {'role': m.fromMe ? 'user' : 'model', 'text': m.text})
          .toList(),
    };

    late final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$_baseUrl/ai/chat'),
            headers: {..._headers, 'x-user-id': userId},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 40));
    } on TimeoutException {
      throw AiOfflineException('timeout');
    } on SocketException {
      throw AiOfflineException('offline');
    } on http.ClientException {
      throw AiOfflineException('offline');
    }

    Map<String, dynamic> body = const {};
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode == 429) {
      final code = body['error'] as String? ?? 'user_limit';
      throw AiLimitException(
        body['message'] as String? ?? 'Daily limit reached.',
        used: body['used'] as int? ?? 0,
        limit: body['limit'] as int? ?? 0,
        global: code == 'global_limit',
      );
    }
    if (res.statusCode != 200) {
      throw AiException(
        body['message'] as String? ?? 'AI request failed (${res.statusCode}).',
        code: body['error'] as String? ?? 'ai_error',
      );
    }

    final usage = body['usage'] as Map<String, dynamic>?;
    return AiReply(
      text: (body['reply'] as String? ?? '').trim(),
      translation: (body['translation'] as String? ?? '').trim(),
      note: (body['note'] as String? ?? '').trim(),
      suggestions: (body['suggestions'] as List? ?? [])
          .whereType<String>()
          .take(3)
          .toList(),
      remaining: usage?['remaining'] as int? ?? -1,
      limit: usage?['limit'] as int? ?? -1,
      model: body['model'] as String? ?? '',
    );
  }

  Future<AiUsage?> usage(String userId) async {
    try {
      final res = await _client
          .get(
            Uri.parse('$_baseUrl/ai/usage'),
            headers: {..._headers, 'x-user-id': userId},
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return AiUsage(
        used: body['used'] as int? ?? 0,
        limit: body['limit'] as int? ?? 10,
      );
    } catch (_) {
      return null;
    }
  }
}
