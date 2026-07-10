import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsProvider);
    final notifier = ref.read(ticketsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Ticket history')),
      body: tickets.isEmpty
          ? const Center(child: Text('No tickets yet'))
          : ListView.builder(
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final t = tickets[index];
                final cancelled = t.status == TicketStatus.cancelled;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        t.paymentMode == PaymentMode.cash
                            ? Icons.payments
                            : Icons.qr_code_2,
                      ),
                    ),
                    title: Text(
                      '${t.fromStop} → ${t.toStop}',
                      style: TextStyle(
                        decoration:
                            cancelled ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      '${t.ticketNo} · ${t.routeCode} · '
                      '${DateFormat('dd MMM, h:mm a').format(t.issuedAt)}\n'
                      '${t.paymentMode == PaymentMode.cash ? 'Cash' : 'UPI'}'
                      '${t.upiRef != null ? ' · ${t.upiRef}' : ''}'
                      '${cancelled ? ' · CANCELLED' : ''}',
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      '₹${t.fare.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cancelled ? Colors.grey : null,
                      ),
                    ),
                    onLongPress: cancelled
                        ? null
                        : () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Cancel ticket?'),
                                content: Text('Cancel ${t.ticketNo}?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('No'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Cancel ticket'),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) await notifier.cancel(t.id);
                          },
                  ),
                );
              },
            ),
    );
  }
}
