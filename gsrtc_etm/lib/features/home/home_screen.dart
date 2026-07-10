import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../history/history_screen.dart';
import '../ticket/issue_ticket_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duty = ref.watch(dutySessionProvider)!;
    final tickets = ref.watch(ticketsProvider);
    final notifier = ref.read(ticketsProvider.notifier);
    final todayCount = notifier.today.length;
    final cash = notifier.todayCash;
    final upi = notifier.todayUpi;
    final total = notifier.todayTotal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GSRTC ETM'),
        actions: [
          IconButton(
            tooltip: 'End duty',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('End duty?'),
                  content: Text(
                    'Today collection: ₹${total.toStringAsFixed(0)}\n'
                    'Tickets: $todayCount',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('End duty'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                ref.read(dutySessionProvider.notifier).endDuty();
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    duty.route.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text('${duty.route.code} · Bus ${duty.busNo}'),
                  Text(
                    '${duty.conductorName} (${duty.conductorId}) · '
                    'Since ${DateFormat.jm().format(duty.startedAt)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Tickets',
                  value: '$todayCount',
                  icon: Icons.confirmation_number_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Cash',
                  value: '₹${cash.toStringAsFixed(0)}',
                  icon: Icons.payments_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'UPI',
                  value: '₹${upi.toStringAsFixed(0)}',
                  icon: Icons.qr_code_2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Today total'),
              trailing: Text(
                '₹${total.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const IssueTicketScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Issue ticket'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('Ticket history'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent tickets',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (tickets.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No tickets yet. Tap Issue ticket to start.'),
              ),
            )
          else
            ...tickets.take(5).map((t) {
              final cancelled = t.status.name == 'cancelled';
              return Card(
                child: ListTile(
                  leading: Icon(
                    t.paymentMode.name == 'cash'
                        ? Icons.payments
                        : Icons.qr_code,
                    color: cancelled ? Colors.grey : null,
                  ),
                  title: Text(
                    '${t.fromStop} → ${t.toStop}',
                    style: TextStyle(
                      decoration:
                          cancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    '${t.ticketNo} · ${DateFormat.jm().format(t.issuedAt)}',
                  ),
                  trailing: Text(
                    '₹${t.fare.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cancelled ? Colors.grey : null,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
