import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/models/dump_item.dart';

class DumpScreen extends ConsumerStatefulWidget {
  const DumpScreen({super.key});

  @override
  ConsumerState<DumpScreen> createState() => _DumpScreenState();
}

class _DumpScreenState extends ConsumerState<DumpScreen> {
  final _controller = TextEditingController();
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submitDump() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    await ref.read(dumpItemsProvider.notifier).addDump(
          content: text,
          source: DumpSource.manual,
          title: _titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim(),
        );

    _controller.clear();
    _titleController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to dump — process when ready')),
      );
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;

    await ref.read(dumpItemsProvider.notifier).addDump(
          content: text,
          source: DumpSource.paste,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pasted into dump')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(dumpItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dump'),
        actions: [
          IconButton(
            onPressed: _pasteFromClipboard,
            icon: const Icon(Icons.content_paste),
            tooltip: 'Paste from clipboard',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Middle ground',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Dump anything here — email text, WhatsApp forwards, notes, '
                  'AI output. Pick it up and move it when you\'re ready.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title (optional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Dump content',
                    hintText: 'Paste work from anywhere…',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _submitDump,
                  icon: const Icon(Icons.add),
                  label: const Text('Add to dump'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Your dump inbox is empty'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _DumpListItem(item: items[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _DumpListItem extends ConsumerWidget {
  const _DumpListItem({required this.item});

  final DumpItem item;

  Color _statusColor(BuildContext context) {
    return switch (item.status) {
      DumpStatus.raw => Colors.orange,
      DumpStatus.triaged => Colors.green,
      DumpStatus.archived => Colors.grey,
    };
  }

  String _sourceLabel() {
    return switch (item.source) {
      DumpSource.manual => 'Manual',
      DumpSource.paste => 'Paste',
      DumpSource.share => 'Share',
      DumpSource.googleGmail => 'Gmail',
      DumpSource.googleCalendar => 'Calendar',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(dumpItemsProvider.notifier);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _statusColor(context).withValues(alpha: 0.15),
          child: Icon(Icons.inbox, color: _statusColor(context), size: 20),
        ),
        title: Text(item.title ?? item.preview),
        subtitle: Text(
          '${_sourceLabel()} · ${DateFormat('MMM d, h:mm a').format(item.createdAt)} · ${item.status.name}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(item.content),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    if (item.status == DumpStatus.raw)
                      FilledButton.tonal(
                        onPressed: () => notifier.triage(item.id),
                        child: const Text('Mark processed'),
                      ),
                    OutlinedButton(
                      onPressed: () => notifier.archive(item.id),
                      child: const Text('Archive'),
                    ),
                    TextButton(
                      onPressed: () => notifier.delete(item.id),
                      child: const Text('Delete'),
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
