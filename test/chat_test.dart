import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pypath/core/constants/app_constants.dart';
import 'package:pypath/core/errors/exceptions.dart';
import 'package:pypath/core/errors/failures.dart';
import 'package:pypath/domain/models/chat_message.dart';
import 'package:pypath/services/chat_service.dart';
import 'package:pypath/services/gemini_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _context = TutorContext(
  currentPhase: 3,
  phaseTitle: 'SQL & Databases',
  completedTopics: 21,
  goal: 'Get a Job',
);

/// A successful backend reply.
http.Response _reply(String text) => http.Response(
  jsonEncode({'reply': text}),
  200,
  headers: {'content-type': 'application/json'},
);

/// A backend error: {"detail": {"code", "message"}}.
http.Response _error(int status, String code, [String message = '']) =>
    http.Response(
      jsonEncode({
        'detail': {'code': code, 'message': message},
      }),
      status,
    );

ChatService _service(http.Client client) => ChatService(
  client: GeminiClient(client: client, url: 'https://api.test/chat'),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('backend URL constant: production unless useLocalBackend', () {
    expect(useLocalBackend, isFalse, reason: 'ship with the production URL');
    expect(backendUrl, productionBackendUrl);
    expect(localBackendUrl, 'http://10.0.2.2:8000/chat');
    expect(GeminiClient().endpoint, Uri.parse(backendUrl));
  });

  test(
    'POSTs message, history, phase, progress and goal to the backend',
    () async {
      late Map<String, dynamic> body;
      late http.Request captured;
      final chat = _service(
        MockClient((request) async {
          captured = request;
          body = jsonDecode(request.body) as Map<String, dynamic>;
          return _reply('A list stores items in order: `[1, 2, 3]`.');
        }),
      );

      await chat.send('What is a list?', _context);

      expect(captured.method, 'POST');
      expect(captured.url.toString(), 'https://api.test/chat');
      expect(captured.headers['Content-Type'], startsWith('application/json'));
      expect(
        captured.url.queryParameters,
        isEmpty,
        reason: 'no API key is sent',
      );
      expect(body['message'], 'What is a list?');
      expect(body['history'], isEmpty);
      expect(body['phase'], 3);
      expect(body['phase_title'], 'SQL & Databases');
      expect(body['completed_topics'], 21);
      expect(body['goal'], 'Get a Job');

      expect(chat.messages.length, 2);
      expect(chat.messages.last.role, ChatRole.assistant);
      expect(chat.messages.last.content, startsWith('A list stores'));
      expect(chat.isSending, isFalse);
      expect(chat.lastError, isNull);
    },
  );

  test(
    'history: user/assistant roles; only the last 10 are saved and sent',
    () async {
      late Map<String, dynamic> body;
      final client = MockClient((request) async {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return _reply('ok');
      });
      final chat = _service(client);
      for (var i = 0; i < 7; i++) {
        await chat.send('question $i', _context);
      }
      // The last 10 messages are: ok, q2, ok, q3, ok, q4, ok, q5, ok, q6.
      // q6 is the new message; the 9 before it are the history.
      expect(body['message'], 'question 6');
      final history = (body['history'] as List).cast<Map<String, dynamic>>();
      expect(history.length, 9);
      expect(history.first, {'role': 'assistant', 'content': 'ok'});
      expect(history[1], {'role': 'user', 'content': 'question 2'});
      expect(history.last['content'], 'ok');

      final reloaded = _service(client);
      await reloaded.ensureLoaded();
      expect(reloaded.messages.length, ChatService.historyLimit);
      expect(reloaded.messages.last.content, 'ok');
      expect(reloaded.messages.first.content, 'question 2');
    },
  );

  test('buildRequest splits the newest user message from the history', () {
    final t = DateTime(2026);
    final body = GeminiClient.buildRequest(
      context: _context,
      historyLimit: 2,
      history: [
        ChatMessage(role: ChatRole.user, content: 'a', time: t),
        ChatMessage(role: ChatRole.assistant, content: 'b', time: t),
        ChatMessage(role: ChatRole.user, content: 'c', time: t),
        ChatMessage(role: ChatRole.user, content: 'new', time: t),
      ],
    );
    expect(body['message'], 'new');
    expect(body['history'], [
      {'role': 'assistant', 'content': 'b'},
      {'role': 'user', 'content': 'c'},
    ]);
  });

  test(
    'rate limit vs. daily quota use the backend codes and messages',
    () async {
      Future<ChatException?> run(http.Response r) async {
        final chat = _service(MockClient((_) async => r));
        await chat.send('hi', _context);
        expect(
          chat.messages.last.isUser,
          isTrue,
          reason: 'user message kept for retry',
        );
        expect(chat.isSending, isFalse);
        return chat.lastError;
      }

      final rate = await run(_error(429, 'rate_limited', 'Wait a minute.'));
      expect(rate?.type, ChatErrorType.rateLimited);
      expect(rate?.message, 'Wait a minute.');
      expect(
        (await run(_error(429, 'quota_exceeded')))?.type,
        ChatErrorType.quotaExceeded,
      );
      expect(
        (await run(_error(429, 'quota_exceeded')))?.message,
        contains('tomorrow'),
      );
    },
  );

  test('no internet → network error, then retry succeeds', () async {
    var online = false;
    final chat = _service(
      MockClient((_) async {
        if (!online) throw http.ClientException('Failed host lookup');
        return _reply('Back online!');
      }),
    );

    await chat.send('hello', _context);
    expect(chat.lastError?.type, ChatErrorType.network);
    expect(chat.lastError?.message, contains('internet'));

    online = true;
    await chat.retry(_context);
    expect(chat.lastError, isNull);
    expect(chat.messages.map((m) => m.content), ['hello', 'Back online!']);
  });

  test(
    'server, config, timeout, blocked, bad request and non-JSON errors',
    () async {
      Future<ChatErrorType?> run(http.Response r) async {
        final chat = _service(MockClient((_) async => r));
        await chat.send('hi', _context);
        return chat.lastError?.type;
      }

      expect(await run(_error(503, 'server')), ChatErrorType.server);
      expect(await run(_error(503, 'server_config')), ChatErrorType.server);
      expect(
        await run(_error(502, 'upstream_unreachable')),
        ChatErrorType.server,
      );
      expect(await run(_error(504, 'timeout')), ChatErrorType.timeout);
      expect(await run(_error(400, 'blocked')), ChatErrorType.blocked);
      expect(await run(_error(422, 'bad_request')), ChatErrorType.badRequest);
      // Wrong URL / host error page (not our JSON).
      expect(await run(http.Response('Not Found', 404)), ChatErrorType.server);
      expect(
        await run(http.Response('<html>Bad gateway</html>', 502)),
        ChatErrorType.server,
      );
      expect(
        await run(http.Response('{"oops": 1}', 200)),
        ChatErrorType.unknown,
      );
      expect(await run(http.Response('teapot', 418)), ChatErrorType.unknown);
    },
  );

  test('clear chat removes messages from memory and disk', () async {
    final chat = _service(MockClient((_) async => _reply('hey')));
    await chat.send('hi', _context);
    expect(chat.messages, hasLength(2));
    await chat.clear();
    expect(chat.messages, isEmpty);
    final reloaded = _service(MockClient((_) async => _reply('x')));
    await reloaded.ensureLoaded();
    expect(reloaded.messages, isEmpty);
  });
}
