import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';
import 'payment_sheet.dart';

class ConductorTripScreen extends ConsumerWidget {
  const ConductorTripScreen({super.key, required this.service});

  final BusService service;

  Color _seatColor(BuildContext context, SeatState state) {
    return switch (state) {
      SeatState.free => const Color(0xFF1B8F5A),
      SeatState.occupied => const Color(0xFFB42318),
      SeatState.onlineBooked => const Color(0xFF175CD3),
    };
  }

  Future<void> _onSeatTap(
    BuildContext context,
    WidgetRef ref,
    String seat,
    SeatState state,
  ) async {
    if (state != SeatState.free) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state == SeatState.onlineBooked
                ? 'Seat $seat is online booked'
                : 'Seat $seat already occupied',
          ),
        ),
      );
      return;
    }

    final mode = await showPaymentSheet(
      context,
      title: 'Seat $seat · ₹${service.fare.toStringAsFixed(0)}',
    );
    if (mode == null || !context.mounted) return;

    try {
      final ticket = await ref.read(ticketsProvider.notifier).issueSeat(
            service: service,
            seatLabel: seat,
            mode: mode,
            upiRef: mode == PaymentMode.upiQr ? 'UPI-DEMO' : null,
          );
      ref.read(occupancyTickProvider.notifier).state++;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Issued ${ticket.ticketNo} · Seat $seat')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _onStanding(BuildContext context, WidgetRef ref) async {
    final occ = watchOccupancy(ref, service);
    if (!occ.seatsFull) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seats still free — sell a seat first'),
        ),
      );
      return;
    }

    final mode = await showPaymentSheet(
      context,
      title: 'Standing · ₹${service.fare.toStringAsFixed(0)}',
    );
    if (mode == null || !context.mounted) return;

    try {
      final ticket = await ref.read(ticketsProvider.notifier).issueStanding(
            service: service,
            mode: mode,
            upiRef: mode == PaymentMode.upiQr ? 'UPI-DEMO' : null,
          );
      ref.read(occupancyTickProvider.notifier).state++;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Issued ${ticket.ticketNo} · Standing')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seats = watchSeats(ref, service.id);
    final occ = watchOccupancy(ref, service);
    final labels = seats.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(service.code),
        actions: [
          TextButton(
            onPressed: occ.seatsFull ? () => _onStanding(context, ref) : null,
            child: Text(
              'Standing',
              style: TextStyle(
                color: occ.seatsFull ? Colors.white : Colors.white54,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    occ.passengerLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _Legend(color: _seatColor(context, SeatState.free), label: 'Free'),
                _Legend(
                    color: _seatColor(context, SeatState.occupied),
                    label: 'Sold'),
                _Legend(
                    color: _seatColor(context, SeatState.onlineBooked),
                    label: 'Online'),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.1,
              ),
              itemCount: labels.length,
              itemBuilder: (context, index) {
                final seat = labels[index];
                final state = seats[seat] ?? SeatState.free;
                return Material(
                  color: _seatColor(context, state),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _onSeatTap(context, ref, seat, state),
                    child: Center(
                      child: Text(
                        seat,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.tonalIcon(
                onPressed:
                    occ.seatsFull ? () => _onStanding(context, ref) : null,
                icon: const Icon(Icons.airline_seat_recline_normal),
                label: Text(
                  occ.seatsFull
                      ? 'Add standing passenger'
                      : 'Standing unlocks when seats are full',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
