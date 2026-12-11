/// Custom exceptions thrown by the data and service layers.
library;

import 'failures.dart';

/// A friendly, displayable error from the chat API.
class ChatException implements Exception {
  final ChatErrorType type;
  final String message;
  const ChatException(this.type, this.message);

  @override
  String toString() => 'ChatException($type): $message';
}
