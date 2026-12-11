import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import 'chat_screen.dart';

/// Full-screen code viewer: syntax highlighting, copy, open in Replit,
/// "explain with AI" and share.
class CodePlaygroundScreen extends StatefulWidget {
  static const String routeName = '/playground';
  static final Uri replitUrl = Uri.parse('https://replit.com/languages/python');

  final String title;
  final String code;

  /// Topic title, used for the share subject and the AI prompt.
  final String? topicTitle;

  const CodePlaygroundScreen({
    super.key,
    required this.title,
    required this.code,
    this.topicTitle,
  });

  static Future<void> open(
    BuildContext context, {
    required String title,
    required String code,
    String? topicTitle,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => CodePlaygroundScreen(
          title: title,
          code: code,
          topicTitle: topicTitle,
        ),
      ),
    );
  }

  /// Best-guess highlight.js language for a snippet.
  static String detectLanguage(String code) {
    final c = code.trimLeft();
    final hasPython = RegExp(
      r'^\s*(import |from \w+ import|def |class |print\()',
      multiLine: true,
    ).hasMatch(code);
    if (RegExp(r'^FROM \S+', multiLine: true).hasMatch(c) &&
        RegExp(r'^(RUN|COPY|CMD|WORKDIR) ', multiLine: true).hasMatch(c)) {
      return 'dockerfile';
    }
    if (!hasPython && RegExp(r'^\s*jobs:\s*$', multiLine: true).hasMatch(c)) {
      return 'yaml';
    }
    if (!hasPython &&
        RegExp(
          r'^\s*(SELECT|CREATE TABLE|INSERT INTO|UPDATE|DELETE FROM|WITH)\b',
          multiLine: true,
        ).hasMatch(c)) {
      return 'sql';
    }
    if (!hasPython &&
        RegExp(
          r'^\s*(\$ |pip |aws |docker |git |cd |mkdir |python -m )',
          multiLine: true,
        ).hasMatch(c)) {
      return 'bash';
    }
    return 'python';
  }

  @override
  State<CodePlaygroundScreen> createState() => _CodePlaygroundScreenState();
}

class _CodePlaygroundScreenState extends State<CodePlaygroundScreen> {
  double _fontSize = 13;
  late final String _language = CodePlaygroundScreen.detectLanguage(
    widget.code,
  );

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
      );
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
      if (mounted) _snack('Code copied to clipboard');
    } catch (_) {
      if (mounted) _snack('Could not copy the code.');
    }
  }

  /// Replit has no "open with this code" link, so: copy, then open the
  /// Python playground where the learner pastes it.
  Future<void> _openReplit() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
      final ok = await launchUrl(
        CodePlaygroundScreen.replitUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      _snack(
        ok ? 'Code copied — paste it into Replit\'s editor and press Run ▶' : 'Could not open the browser. Code is copied — visit replit.com/languages/python',
      );
    } catch (_) {
      if (mounted) {
        _snack('Could not open Replit. Code is copied to your clipboard.');
      }
    }
  }

  void _explain() {
    final about = widget.topicTitle == null
        ? ''
        : ' (from the topic "${widget.topicTitle}")';
    ChatScreen.open(
      context,
      initialMessage:
          'Explain this code$about step by step, in simple words:\n'
          '```$_language\n${widget.code.trim()}\n```',
    );
  }

  Future<void> _share() async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: widget.code,
          subject:
              '${widget.title}${widget.topicTitle != null ? ' — ${widget.topicTitle}' : ''} (PyPath)',
        ),
      );
    } catch (_) {
      if (mounted) _snack('Sharing is not available here. Use Copy instead.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lines = '\n'.allMatches(widget.code.trimRight()).length + 1;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$_language • $lines lines',
              style: textTheme.labelSmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Smaller text',
            onPressed: _fontSize > 10
                ? () => setState(() => _fontSize -= 1)
                : null,
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'Bigger text',
            onPressed: _fontSize < 20
                ? () => setState(() => _fontSize += 1)
                : null,
            icon: const Icon(Icons.text_increase_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              decoration: BoxDecoration(
                color:
                    atomOneDarkTheme['root']?.backgroundColor ??
                    AppTheme.codeBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Scrollbar(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: HighlightView(
                      widget.code.trimRight(),
                      language: _language,
                      theme: atomOneDarkTheme,
                      padding: const EdgeInsets.all(16),
                      textStyle: AppTheme.codeStyle(fontSize: _fontSize),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _explain,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Explain this code'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.copy_rounded,
                        label: 'Copy',
                        onTap: _copy,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.play_circle_outline_rounded,
                        label: 'Open in Replit',
                        onTap: _openReplit,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.share_rounded,
                        label: 'Share',
                        onTap: _share,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      icon: Icon(icon, size: 18),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}
