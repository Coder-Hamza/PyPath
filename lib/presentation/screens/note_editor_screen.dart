import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notes_service.dart';
import '../widgets/app_icons.dart';

/// Runs [action] once calls stop for [delay] (used for note auto-save).
class Debouncer {
  final Duration delay;
  Timer? _timer;
  Debouncer({this.delay = const Duration(seconds: 1)});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  bool get isPending => _timer?.isActive ?? false;

  void cancel() => _timer?.cancel();
}

enum _SaveState { idle, editing, saved }

/// Personal note for one topic. Auto-saves 1 second after typing stops,
/// and again when leaving the screen.
class NoteEditorScreen extends StatefulWidget {
  static const String routeName = '/note';

  final String topicId;
  final String topicTitle;

  const NoteEditorScreen({
    super.key,
    required this.topicId,
    required this.topicTitle,
  });

  static Future<void> open(
    BuildContext context, {
    required String topicId,
    required String topicTitle,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) =>
            NoteEditorScreen(topicId: topicId, topicTitle: topicTitle),
      ),
    );
  }

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final NotesService _notes = context.read<NotesService>();
  late final TextEditingController _controller = TextEditingController(
    text: _notes.noteText(widget.topicId),
  );
  final _debouncer = Debouncer();
  _SaveState _state = _SaveState.idle;

  void _onChanged(String _) {
    setState(() => _state = _SaveState.editing);
    _debouncer.run(_save);
  }

  Future<void> _save() async {
    await _notes.saveNote(widget.topicId, _controller.text);
    if (mounted) setState(() => _state = _SaveState.saved);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('Your note for this topic will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _debouncer.cancel();
    _controller.clear();
    await _notes.deleteNote(widget.topicId);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    // Flush a pending save so nothing typed is lost.
    if (_debouncer.isPending) {
      _debouncer.cancel();
      _notes.saveNote(widget.topicId, _controller.text);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = switch (_state) {
      _SaveState.idle => '',
      _SaveState.editing => 'Saving…',
      _SaveState.saved => 'Saved',
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My notes',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              widget.topicTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _state == _SaveState.saved
                  ? IconText(
                      Icons.check_circle_rounded,
                      status,
                      key: ValueKey(status),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppTheme.success,
                      ),
                    )
                  : Text(
                      status,
                      key: ValueKey(status),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
            ),
          ),
          IconButton(
            tooltip: 'Delete note',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: TextField(
          key: const ValueKey('note-field'),
          controller: _controller,
          onChanged: _onChanged,
          autofocus: _controller.text.isEmpty,
          expands: true,
          maxLines: null,
          minLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          textAlignVertical: TextAlignVertical.top,
          style: textTheme.bodyLarge?.copyWith(height: 1.6),
          decoration: InputDecoration(
            hintText:
                'Write anything: key points, questions, your own examples…\n'
                'Auto-saves as you type.',
            filled: true,
            fillColor: AppTheme.card,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AppTheme.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AppTheme.cardBorder),
            ),
          ),
        ),
      ),
    );
  }
}
