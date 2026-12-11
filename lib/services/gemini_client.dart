import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../core/errors/exceptions.dart';
import '../core/errors/failures.dart';
import '../domain/models/chat_message.dart';

/// What PyPath AI knows about the learner when answering.
class TutorContext {
  final int currentPhase;
  final String phaseTitle;
  final int completedTopics;
  final String? goal;

  const TutorContext({
    required this.currentPhase,
    required this.phaseTitle,
    required this.completedTopics,
    this.goal,
  });
}

/// Client for the PyPath backend's `POST /chat`, which calls Gemini.
///
/// Request:  {"message", "history", "phase", "phase_title",
///            "completed_topics", "goal"}
/// Reply:    {"reply": "..."}
/// Errors:   {"detail": {"code": "...", "message": "..."}}
class GeminiClient {
  final http.Client _client;
  final Duration timeout;
  final Uri endpoint;

  GeminiClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 60),
    String url = backendUrl,
  }) : _client = client ?? http.Client(),
       endpoint = Uri.parse(url);

  /// The JSON body for the backend. [history] is the conversation so far
  /// with the new user message last; that message goes in `message` and the
  /// messages before it (at most [historyLimit]) in `history`.
  static Map<String, dynamic> buildRequest({
    required TutorContext context,
    required List<ChatMessage> history,
    int historyLimit = 10,
  }) {
    final lastUser = history.lastIndexWhere((m) => m.isUser);
    final message = lastUser == -1 ? '' : history[lastUser].content;
    final before = lastUser == -1 ? history : history.sublist(0, lastUser);
    final recent = before.length > historyLimit
        ? before.sublist(before.length - historyLimit)
        : before;
    return {
      'message': message,
      'history': [
        for (final m in recent)
          {'role': m.isUser ? 'user' : 'assistant', 'content': m.content},
      ],
      'phase': context.currentPhase,
      'phase_title': context.phaseTitle,
      'completed_topics': context.completedTopics,
      'goal': context.goal,
    };
  }

  /// Sends the conversation and returns the tutor's reply.
  /// Throws [ChatException] on every failure.
  Future<String> complete({
    required TutorContext context,
    required List<ChatMessage> history,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            endpoint,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(buildRequest(context: context, history: history)),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const ChatException(
        ChatErrorType.timeout,
        'PyPath AI took too long to answer. Check your connection and try again.',
      );
    } on http.ClientException {
      // Socket errors (no internet, DNS failure) surface as ClientException.
      throw const ChatException(
        ChatErrorType.network,
        'No internet connection. Connect to Wi-Fi or mobile data and try again.',
      );
    } catch (_) {
      throw const ChatException(
        ChatErrorType.network,
        'Could not reach PyPath AI. Check your internet connection and try again.',
      );
    }

    if (response.statusCode == 200) return _parseReply(response);
    throw _errorFor(response);
  }

  String _parseReply(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final reply = (data as Map<String, dynamic>)['reply'];
      if (reply is String && reply.trim().isNotEmpty) return reply.trim();
    } catch (_) {
      // Fall through to the error below.
    }
    throw const ChatException(
      ChatErrorType.unknown,
      'Got an unexpected reply from PyPath AI. Please try again.',
    );
  }

  /// Maps the backend's `detail.code` (or, for non-JSON replies such as a
  /// wrong URL, the status code) to a [ChatException].
  ChatException _errorFor(http.Response response) {
    var code = '';
    var message = '';
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final detail = (data as Map<String, dynamic>)['detail'];
      if (detail is Map) {
        code = '${detail['code'] ?? ''}';
        message = '${detail['message'] ?? ''}';
      }
    } catch (_) {
      // Not our JSON (e.g. a proxy error page).
    }

    ChatException make(ChatErrorType type, String fallback) =>
        ChatException(type, message.isNotEmpty ? message : fallback);

    switch (code) {
      case 'rate_limited':
        return make(
          ChatErrorType.rateLimited,
          'Too many requests right now. Wait a minute and try again.',
        );
      case 'quota_exceeded':
        return make(
          ChatErrorType.quotaExceeded,
          'PyPath AI has reached today\'s free limit. Try again tomorrow.',
        );
      case 'timeout':
        return make(
          ChatErrorType.timeout,
          'PyPath AI took too long to answer. Please try again.',
        );
      case 'blocked':
        return make(
          ChatErrorType.blocked,
          'PyPath AI could not answer that message. Try rephrasing your question.',
        );
      case 'bad_request':
        return make(
          ChatErrorType.badRequest,
          'PyPath AI could not process this message.',
        );
      case 'server':
      case 'server_config':
      case 'upstream_unreachable':
      case 'empty_reply':
        return make(
          ChatErrorType.server,
          'PyPath AI is having trouble right now. Please try again shortly.',
        );
    }

    final status = response.statusCode;
    if (status == 429) {
      return make(
        ChatErrorType.rateLimited,
        'Too many requests right now. Wait a minute and try again.',
      );
    }
    if (status == 404 || status >= 500) {
      return make(
        ChatErrorType.server,
        'PyPath AI is not reachable right now. Please try again shortly.',
      );
    }
    if (status == 400 || status == 422) {
      return make(
        ChatErrorType.badRequest,
        'PyPath AI could not process this message.',
      );
    }
    return make(
      ChatErrorType.unknown,
      'Something went wrong (error $status). Please try again.',
    );
  }

  void close() => _client.close();
}
