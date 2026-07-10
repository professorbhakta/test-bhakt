import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import 'service_detail_screen.dart';

class PassengerHomeScreen extends ConsumerStatefulWidget {
  const PassengerHomeScreen({super.key});

  @override
  ConsumerState<PassengerHomeScreen> createState() =>
      _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends ConsumerState<PassengerHomeScreen> {
  Station? _from;
  Station? _to;

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(servicesProvider);
    final booking = ref.watch(confirmedBookingProvider);
    _from ??= stations.first;
    _to ??= stations[3];

    final filtered = services.where((s) {
      return s.from.id == _from!.id && s.to.id == _to!.id;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seatly'),
        actions: [
          if (booking != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  'PNR ${booking.pnr}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Asaan sawari — know before you board',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Station>(
            // ignore: deprecated_member_use
            value: _from,
            decoration: const InputDecoration(
              labelText: 'From station',
              border: OutlineInputBorder(),
            ),
            items: stations
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
            onChanged: (s) => setState(() => _from = s),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Station>(
            // ignore: deprecated_member_use
            value: _to,
            decoration: const InputDecoration(
              labelText: 'To station',
              border: OutlineInputBorder(),
            ),
            items: stations
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
            onChanged: (s) => setState(() => _to = s),
          ),
          const SizedBox(height: 20),
          Text('Line-up & timings',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No services for this pair in the demo data. '
                  'Try Ahmedabad → Vadodara.',
                ),
              ),
            )
          else
            ...filtered.map((service) {
              final occ = watchOccupancy(ref, service);
              final canTrack = booking?.serviceId == service.id;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('${service.code} · ${service.name}'),
                  subtitle: Text(
                    '${DateFormat.jm().format(service.departAt)} → '
                    '${DateFormat.jm().format(service.arriveAt)}\n'
                    '${occ.passengerLabel}'
                    '${canTrack ? '\n✓ Confirmed seat ${booking!.seatLabel} — track unlocked' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ServiceDetailScreen(service: service),
                      ),
                    );
                  },
                ),
              );
            }),
        ],
      ),
    );
  }
}
