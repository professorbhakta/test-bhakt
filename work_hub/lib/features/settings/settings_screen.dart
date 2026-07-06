import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(googleAccountProvider);
    final dumpCount = ref.watch(dumpItemsProvider).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Work Hub'),
            subtitle: Text('Personal MVP · v0.1.0'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.inbox),
            title: const Text('Dump inbox items'),
            trailing: Text('$dumpCount'),
          ),
          account.when(
            data: (info) => ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Google account'),
              subtitle: Text(info?.email ?? 'Not connected'),
            ),
            loading: () => const ListTile(
              leading: Icon(Icons.account_circle),
              title: Text('Google account'),
              subtitle: Text('Loading…'),
            ),
            error: (_, _) => const ListTile(
              leading: Icon(Icons.account_circle),
              title: Text('Google account'),
              subtitle: Text('Not connected'),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Spiral model: Google only for now. Dump inbox is your middle ground — '
              'paste from WhatsApp, email, AI chats, or anywhere. More connectors later.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
