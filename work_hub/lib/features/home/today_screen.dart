import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/models/dump_item.dart';
import '../../core/models/google_snapshot.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dumps = ref.watch(dumpItemsProvider);
    final rawDumps = dumps.where((d) => d.status == DumpStatus.raw).toList();
    final events = ref.watch(googleEventsProvider);
    final account = ref.watch(googleAccountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Today'),
            Text(
              DateFormat('EEEE, MMM d').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: 'Dump inbox',
            subtitle: '${rawDumps.length} unprocessed',
            icon: Icons.inbox,
          ),
          if (rawDumps.isEmpty)
            const _EmptyCard(
              message: 'Nothing in your dump yet. Add work from the Dump tab.',
            )
          else
            ...rawDumps.take(3).map((item) => _DumpTile(item: item)),

          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Google Calendar',
            subtitle: account.when(
              data: (info) => info?.email ?? 'Not connected',
              loading: () => 'Checking…',
              error: (_, _) => 'Not connected',
            ),
            icon: Icons.calendar_month,
          ),
          events.when(
            data: (list) {
              if (list.isEmpty) {
                return const _EmptyCard(
                  message: 'No upcoming events or Google not connected.',
                );
              }
              return Column(
                children: list
                    .take(5)
                    .map((event) => _EventTile(event: event))
                    .toList(),
              );
            },
            loading: () => const Center(child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )),
            error: (e, _) => _EmptyCard(message: 'Calendar: $e'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

class _DumpTile extends StatelessWidget {
  const _DumpTile({required this.item});

  final DumpItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.note_alt_outlined),
        title: Text(item.title ?? item.preview),
        subtitle: Text(DateFormat.jm().format(item.createdAt)),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final GoogleCalendarEventSnapshot event;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.event),
        title: Text(event.title),
        subtitle: Text(
          DateFormat('MMM d · h:mm a').format(event.start),
        ),
      ),
    );
  }
}
