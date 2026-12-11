import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors/exceptions.dart';
import '../core/errors/failures.dart';
import '../domain/models/chat_message.dart';
import 'gemini_client.dart';

export 'gemini_client.dart' show TutorContext;

/// Chat state for the PyPath AI tutor: messages, loading and errors.
///
/// Replies come from the PyPath backend (see [backendUrl]); no API key is
/// needed in the app.
///
/// The last [historyLimit] messages are saved in SharedPreferences and are
/// also the conversation context sent to the backend.
class ChatService extends ChangeNotifier {
  static const String _historyKey = 'pypath_chat_history';
  static const int historyLimit = 10;

  final GeminiClient _client;

  ChatService({GeminiClient? client}) : _client = client ?? GeminiClient();

  final List<ChatMessage> _messages = [];
  bool _loaded = false;
  bool _sending = false;
  ChatException? _lastError;
  Future<void>? _loading;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoaded => _loaded;
  bool get isSending => _sending;
  ChatException? get lastError => _lastError;

  /// Loads the saved history. Safe to call
  /// many times; the work happens once.
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        _messages
          ..clear()
          ..addAll(list.map(ChatMessage.fromJson).whereType<ChatMessage>());
      }
    } catch (_) {
      _messages.clear();
    }
    _loaded = true;
    notifyListeners();
  }

  /// Sends a user message and waits for the reply.
  /// Errors never throw: they are exposed through [lastError].
  Future<void> send(String text, TutorContext context) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    await ensureLoaded();
    _messages.add(
      ChatMessage(role: ChatRole.user, content: trimmed, time: DateTime.now()),
    );
    await _persist();
    await _requestReply(context);
  }

  /// Retries the last user message after an error.
  Future<void> retry(TutorContext context) async {
    if (_sending || _messages.isEmpty || !_messages.last.isUser) return;
    await _requestReply(context);
  }

  Future<void> _requestReply(TutorContext context) async {
    _sending = true;
    _lastError = null;
    notifyListeners();

    try {
      final recent = _messages.length > historyLimit
          ? _messages.sublist(_messages.length - historyLimit)
          : _messages;
      final reply = await _client.complete(context: context, history: recent);
      _messages.add(
        ChatMessage(
          role: ChatRole.assistant,
          content: reply,
          time: DateTime.now(),
        ),
      );
      await _persist();
    } on ChatException catch (e) {
      _lastError = e;
    } catch (_) {
      _lastError = const ChatException(
        ChatErrorType.unknown,
        'Something went wrong. Please try again.',
      );
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  /// Deletes every message (memory and disk).
  Future<void> clear() async {
    _messages.clear();
    _lastError = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (_) {
      // Nothing saved to remove.
    }
    notifyListeners();
  }

  void dismissError() {
    _lastError = null;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recent = _messages.length > historyLimit
          ? _messages.sublist(_messages.length - historyLimit)
          : _messages;
      await prefs.setString(
        _historyKey,
        jsonEncode(recent.map((m) => m.toJson()).toList()),
      );
    } catch (_) {
      // History is a convenience; never break the chat because of it.
    }
  }
}
