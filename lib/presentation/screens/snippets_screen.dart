import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/snippet_model.dart';
import '../../services/snippet_service.dart';
import '../widgets/code_block.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';

/// Saves [code] (e.g. a lesson example) to My Snippets with a suggested tag.
Future<void> saveCodeAsSnippet(
  BuildContext context, {
  required String title,
  required String code,
  String? topicId,
}) async {
  final snippets = context.read<SnippetService>();
  final messenger = ScaffoldMessenger.of(context);
  if (snippets.containsCode(code)) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Already in My Snippets ✓')));
    return;
  }
  await snippets.add(
    title: title,
    code: code,
    tags: [SnippetService.suggestTag(topicId)],
    topicId: topicId,
  );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Saved to My Snippets 📌'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: SnippetsScreen.routeName),
              builder: (_) => const SnippetsScreen(),
            ),
          ),
        ),
      ),
    );
}

/// "My Snippets": personal code library with tags and search.
class SnippetsScreen extends StatefulWidget {
  static const String routeName = '/snippets';
  const SnippetsScreen({super.key});

  @override
  State<SnippetsScreen> createState() => _SnippetsScreenState();
}

class _SnippetsScreenState extends State<SnippetsScreen> {
  final _search = TextEditingController();
  String? _tag;
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final service = context.read<SnippetService>();
    await Future.wait([
      service.reload(),
      Future<void>.delayed(const Duration(milliseconds: 500)),
    ]);
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _edit([Snippet? snippet]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: SnippetEditorScreen.routeName),
        builder: (_) => SnippetEditorScreen(snippet: snippet),
      ),
    );
  }

  Future<void> _delete(Snippet s) async {
    final service = context.read<SnippetService>();
    await service.delete(s.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${s.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => service.restore(s),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<SnippetService>();
    final results = service.search(_search.text, tag: _tag);

    return Scaffold(
      appBar: AppBar(title: Text('My Snippets (${service.count})')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-snippet',
        onPressed: () => _edit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New snippet'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const ValueKey('snippet-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search snippets…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(_search.clear),
                      ),
                filled: true,
                fillColor: AppTheme.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final tag in [null, ...service.allTags])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag ?? 'All'),
                      selected: _tag == tag,
                      onSelected: (_) => setState(() => _tag = tag),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: AppTheme.accent,
              child: _refreshing
                  ? const ListSkeleton(itemHeight: 150)
                  : results.isEmpty
                  ? EmptyState(
                      art: EmptyArt.notes,
                      title: service.count == 0
                          ? 'No snippets yet'
                          : 'No matches',
                      message: service.count == 0
                          ? 'Save code from any lesson with the 📌 button, or write your own.'
                          : 'Try another search or tag.',
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _SnippetCard(
                        snippet: results[i],
                        onEdit: () => _edit(results[i]),
                        onDelete: () => _delete(results[i]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnippetCard extends StatelessWidget {
  final Snippet snippet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _SnippetCard({
    required this.snippet,
    required this.onEdit,
    required this.onDelete,
  });

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: snippet.code));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Code copied ✓')));
    }
  }

  Future<void> _share(BuildContext context) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '# ${snippet.title}\n${snippet.code}',
          subject: snippet.title,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sharing is not available here.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppTheme.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    snippet.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Snippet actions',
                  onSelected: (v) => switch (v) {
                    'copy' => _copy(context),
                    'share' => _share(context),
                    'edit' => onEdit(),
                    _ => onDelete(),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'copy', child: Text('Copy')),
                    PopupMenuItem(value: 'share', child: Text('Share')),
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final tag in snippet.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '#$tag',
                      style: t.labelSmall?.copyWith(color: AppTheme.accent),
                    ),
                  ),
                if (!snippet.isCustom)
                  Text(
                    'from a lesson',
                    style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CodeBlock(code: _preview(snippet.code), showCopy: false),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                ),
                TextButton.icon(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit snippet',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete snippet',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppTheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _preview(String code) {
    final lines = code.split('\n');
    return lines.length <= 12 ? code : '${lines.take(12).join('\n')}\n# …';
  }
}

/// Add or edit a snippet: title, tags and code.
class SnippetEditorScreen extends StatefulWidget {
  static const String routeName = '/snippet-editor';
  final Snippet? snippet;
  const SnippetEditorScreen({super.key, this.snippet});

  @override
  State<SnippetEditorScreen> createState() => _SnippetEditorScreenState();
}

class _SnippetEditorScreenState extends State<SnippetEditorScreen> {
  late final _title = TextEditingController(text: widget.snippet?.title ?? '');
  late final _code = TextEditingController(text: widget.snippet?.code ?? '');
  final _newTag = TextEditingController();
  late final Set<String> _tags = {...?widget.snippet?.tags};
  bool _saving = false;

  bool get _isNew => widget.snippet == null;

  @override
  void initState() {
    super.initState();
    if (_isNew) _tags.add('Personal');
  }

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    _newTag.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_code.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Write some code first.')));
      return;
    }
    setState(() => _saving = true);
    final service = context.read<SnippetService>();
    if (_isNew) {
      await service.add(
        title: _title.text,
        code: _code.text,
        tags: _tags.toList(),
      );
    } else {
      await service.update(
        widget.snippet!.id,
        title: _title.text,
        code: _code.text,
        tags: _tags.toList(),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  void _addTag() {
    final tag = _newTag.text.trim();
    if (tag.isEmpty) return;
    setState(() {
      _tags.add(tag);
      _newTag.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final allTags = {...context.watch<SnippetService>().allTags, ..._tags};
    final t = Theme.of(context).textTheme;
    InputDecoration deco(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppTheme.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New snippet' : 'Edit snippet'),
        actions: [
          TextButton(
            key: const ValueKey('snippet-save'),
            onPressed: _saving ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            key: const ValueKey('snippet-title'),
            controller: _title,
            maxLength: SnippetService.maxTitleLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: deco('Title', hint: 'e.g. Read a CSV with pandas'),
          ),
          Text('Tags', style: t.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final tag in allTags)
                FilterChip(
                  label: Text(tag),
                  selected: _tags.contains(tag),
                  onSelected: (on) =>
                      setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newTag,
                  maxLength: 20,
                  onSubmitted: (_) => _addTag(),
                  decoration: deco('Custom tag').copyWith(counterText: ''),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Add tag',
                onPressed: _addTag,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('snippet-code'),
            controller: _code,
            minLines: 10,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            style: t.bodyMedium?.copyWith(
              fontFamily: 'monospace',
              fontSize: 13.5,
              height: 1.5,
            ),
            decoration: deco('Code', hint: 'print("Hello, PyPath!")').copyWith(
              fillColor: AppTheme.codeBackground,
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}
