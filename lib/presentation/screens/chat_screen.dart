import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/chat_message.dart';
import '../../services/chat_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/empty_state.dart';
import '../widgets/rich_message.dart';
import '../widgets/shimmer_loading.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';

/// PyPath AI: a chat tutor that knows the learner's phase and progress.
class ChatScreen extends StatefulWidget {
  static const String routeName = '/chat';

  /// Sent automatically once the chat is ready (e.g. "Explain this code").
  final String? initialMessage;

  const ChatScreen({super.key, this.initialMessage});

  static Future<void> open(BuildContext context, {String? initialMessage}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => ChatScreen(initialMessage: initialMessage),
      ),
    );
  }

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _initialSent = false;

  static const _suggestions = [
    'What is a Python list?',
    'Explain for vs while loops',
    'How do I read a CSV with pandas?',
    'What should I build for my portfolio?',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final chat = context.read<ChatService>();
    await chat.ensureLoaded();
    if (!mounted) return;
    _sendInitialIfNeeded();
  }

  void _sendInitialIfNeeded() {
    final msg = widget.initialMessage;
    if (_initialSent || msg == null || msg.trim().isEmpty) return;
    _initialSent = true;
    _send(msg);
  }

  /// Offline fallback: the quiz of the next unfinished topic in the
  /// current phase (quizzes work without internet).
  void _openOfflineQuiz() {
    final phase = context.read<ProgressService>().currentPhase;
    final topic = phase.topics.firstWhere(
      (t) => !t.isCompleted,
      orElse: () => phase.topics.first,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: QuizScreen.routeName),
        builder: (_) => QuizScreen(topicId: topic.id),
      ),
    );
  }

  TutorContext _tutorContext() {
    final progress = context.read<ProgressService>();
    final prefs = context.read<UserPrefsService>();
    final phase = progress.currentPhase;
    return TutorContext(
      currentPhase: phase.id,
      phaseTitle: phase.title,
      completedTopics: progress.completedTopicsCount,
      goal: prefs.learningGoal?.label,
    );
  }

  Future<void> _send(String text) async {
    final chat = context.read<ChatService>();
    if (text.trim().isEmpty || chat.isSending) return;
    _input.clear();
    final future = chat.send(text, _tutorContext());
    _scrollToBottom();
    await future;
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear chat?'),
        content: const Text('All messages in this chat will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await context.read<ChatService>().clear();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatService>();
    final progress = context.watch<ProgressService>();
    // Optional so the screen also works where connectivity isn't provided.
    final offline = context.watch<ConnectivityService?>()?.isOffline ?? false;
    final phase = progress.currentPhase;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PyPath AI',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Phase ${phase.id} • ${progress.completedTopicsCount} topics done',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: chat.messages.isEmpty ? null : _confirmClear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: SettingsScreen.routeName),
                builder: (_) => const SettingsScreen(),
              ),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildBody(chat)),
          if (offline || chat.lastError?.type == ChatErrorType.network)
            _OfflineQuizCard(onTakeQuiz: _openOfflineQuiz)
          else if (chat.lastError != null)
            _ErrorBar(
              error: chat.lastError!,
              onRetry: () => chat.retry(_tutorContext()),
              onDismiss: chat.dismissError,
            ),
          _InputBar(
            controller: _input,
            enabled: chat.isLoaded && !chat.isSending && !offline,
            onSend: () => _send(_input.text),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ChatService chat) {
    if (!chat.isLoaded) return const ChatSkeleton();

    if (chat.messages.isEmpty && !chat.isSending) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const EmptyIllustration(art: EmptyArt.chat, size: 130),
          const SizedBox(height: 12),
          Center(
            child: IconText.of(
              AppGlyph.wave,
              'Assalam-o-Alaikum!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ask me anything about Python, SQL, AI/ML or your tech career. '
            'I know which phase you are on.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppTheme.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text(s),
                  avatar: const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppTheme.accent,
                  ),
                  onPressed: () => _send(s),
                ),
            ],
          ),
        ],
      );
    }

    final messages = chat.messages.reversed.toList();
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      itemCount: messages.length + (chat.isSending ? 1 : 0),
      itemBuilder: (context, i) {
        if (chat.isSending) {
          if (i == 0) return const ThinkingBubble();
          i -= 1;
        }
        return _MessageBubble(message: messages[i]);
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message.content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Message copied'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final textTheme = Theme.of(context).textTheme;
    final maxWidth = MediaQuery.sizeOf(context).width * (isUser ? 0.78 : 0.88);
    final style = textTheme.bodyMedium?.copyWith(
      height: 1.5,
      color: isUser ? Colors.white : AppColors.chatText,
    );

    return FadeInUp(
      from: 12,
      duration: const Duration(milliseconds: 250),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                decoration: BoxDecoration(
                  gradient: isUser ? AppTheme.primaryGradient : null,
                  color: isUser ? null : AppTheme.card,
                  border: isUser
                      ? null
                      : Border.all(color: AppTheme.cardBorder),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                ),
                child: isUser
                    ? SelectableText(message.content, style: style)
                    : RichMessage(text: message.content, style: style),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      TimeOfDay.fromDateTime(message.time).format(context),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy message',
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      color: AppTheme.textSecondary,
                      onPressed: () => _copy(context),
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "No internet — try offline quiz instead".
class _OfflineQuizCard extends StatelessWidget {
  final VoidCallback onTakeQuiz;
  const _OfflineQuizCard({required this.onTakeQuiz});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-offline'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppTheme.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: AppTheme.warning, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No internet — try offline quiz instead',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
          TextButton.icon(
            onPressed: onTakeQuiz,
            icon: const Icon(Icons.quiz_rounded, size: 18),
            label: const Text('Quiz'),
          ),
        ],
      ),
    );
  }
}

class _ErrorBar extends StatelessWidget {
  final ChatException error;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _ErrorBar({
    required this.error,
    required this.onRetry,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final offline =
        error.type == ChatErrorType.network ||
        error.type == ChatErrorType.timeout;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(
            offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
            color: AppTheme.error,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error.message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(height: 1.4),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
          IconButton(
            tooltip: 'Dismiss',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.cardBorder)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => enabled ? onSend() : null,
                decoration: InputDecoration(
                  hintText: 'Ask PyPath AI…',
                  filled: true,
                  fillColor: AppTheme.card,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                gradient: enabled ? AppTheme.primaryGradient : null,
                color: enabled ? null : AppTheme.card,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                tooltip: 'Send',
                onPressed: enabled ? onSend : null,
                icon: const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
