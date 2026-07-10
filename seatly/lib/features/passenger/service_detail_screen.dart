import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.service});

  final BusService service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occ = watchOccupancy(ref, service);
    final booking = ref.watch(confirmedBookingProvider);
    final canTrack = booking?.serviceId == service.id;

    return Scaffold(
      appBar: AppBar(title: Text(service.code)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(service.name, style: Theme.of(context).textTheme.titleLarge),
          Text('${service.from.name} → ${service.to.name}'),
          Text('Bus ${service.busNo}'),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(
                'Depart ${DateFormat.jm().format(service.departAt)}',
              ),
              subtitle: Text(
                'Arrive ${DateFormat.jm().format(service.arriveAt)}',
              ),
            ),
          ),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.event_seat),
              title: Text(occ.passengerLabel),
              subtitle: Text(
                'Seated ${occ.seated}/${occ.capacity} · Standing ${occ.standing}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (canTrack) ...[
            FilledButton.icon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Live track (demo)'),
                    content: Text(
                      'Unlocked because seat ${booking!.seatLabel} is confirmed '
                      '(PNR ${booking.pnr}).\n\n'
                      'Map GPS will connect when GSRTC feed is available. '
                      'Demo shows bus ${service.busNo} on route.',
                    ),
                    actions: [
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.gps_fixed),
              label: const Text('Track bus'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Live track unlocks only after a confirmed GSRTC seat. '
                  'You can still see line-up, timing, and availability.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
