import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/models/dump_item.dart';
import '../../core/models/google_snapshot.dart';

class GoogleScreen extends ConsumerWidget {
  const GoogleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(googleAccountProvider);
    final events = ref.watch(googleEventsProvider);
    final emails = ref.watch(googleEmailsProvider);
    final auth = ref.watch(googleAuthServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Google'),
        actions: [
          account.when(
            data: (info) {
              if (info == null) {
                return TextButton(
                  onPressed: () async {
                    await auth.signIn();
                    ref.invalidate(googleAccountProvider);
                    ref.invalidate(googleEventsProvider);
                    ref.invalidate(googleEmailsProvider);
                  },
                  child: const Text('Connect'),
                );
              }
              return IconButton(
                onPressed: () async {
                  await auth.signOut();
                  ref.invalidate(googleAccountProvider);
                  ref.invalidate(googleEventsProvider);
                  ref.invalidate(googleEmailsProvider);
                },
                icon: const Icon(Icons.logout),
                tooltip: 'Disconnect',
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: account.when(
        data: (info) {
          if (info == null) {
            return _ConnectPrompt(
              onConnect: () async {
                await auth.signIn();
                ref.invalidate(googleAccountProvider);
                ref.invalidate(googleEventsProvider);
                ref.invalidate(googleEmailsProvider);
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(googleEventsProvider);
              ref.invalidate(googleEmailsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        info.photoUrl != null ? NetworkImage(info.photoUrl!) : null,
                    child: info.photoUrl == null
                        ? Text(info.email[0].toUpperCase())
                        : null,
                  ),
                  title: Text(info.displayName ?? info.email),
                  subtitle: Text(info.email),
                ),
                const SizedBox(height: 16),
                Text('Upcoming events', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                events.when(
                  data: (list) => list.isEmpty
                      ? const Text('No upcoming events')
                      : Column(
                          children: list
                              .map((e) => _EventCard(event: e))
                              .toList(),
                        ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Error: $e'),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent inbox (7 days)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _importEmailsToDump(ref, emails),
                      icon: const Icon(Icons.download),
                      label: const Text('Import to dump'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                emails.when(
                  data: (list) => list.isEmpty
                      ? const Text('No recent emails')
                      : Column(
                          children:
                              list.map((e) => _EmailCard(email: e)).toList(),
                        ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Error: $e'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Future<void> _importEmailsToDump(
    WidgetRef ref,
    AsyncValue<List<GoogleEmailSnapshot>> emails,
  ) async {
    final list = emails.valueOrNull;
    if (list == null || list.isEmpty) return;

    final notifier = ref.read(dumpItemsProvider.notifier);
    for (final email in list) {
      await notifier.addDump(
        content: '${email.subject}\n\nFrom: ${email.from}\n\n${email.snippet}',
        source: DumpSource.googleGmail,
        title: email.subject,
        metadata: {'gmailId': email.id},
      );
    }
  }
}

class _ConnectPrompt extends StatelessWidget {
  const _ConnectPrompt({required this.onConnect});

  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Connect your Google account',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Read-only access to Calendar and Gmail for your personal workflow. '
              'You can import emails into your dump inbox.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onConnect,
              icon: const Icon(Icons.login),
              label: const Text('Sign in with Google'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final GoogleCalendarEventSnapshot event;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.event),
        title: Text(event.title),
        subtitle: Text(DateFormat('EEE, MMM d · h:mm a').format(event.start)),
        trailing: event.location != null ? const Icon(Icons.place) : null,
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  const _EmailCard({required this.email});

  final GoogleEmailSnapshot email;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.mail_outline),
        title: Text(email.subject, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${email.from}\n${email.snippet}',
            maxLines: 2, overflow: TextOverflow.ellipsis),
        isThreeLine: true,
      ),
    );
  }
}
