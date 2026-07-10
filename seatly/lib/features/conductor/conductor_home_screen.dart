import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'conductor_trip_screen.dart';

class ConductorHomeScreen extends ConsumerWidget {
  const ConductorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Seatly ETM')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Seat first → payment starts. Standing when seats are full.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          ...services.map((service) {
            final occ = watchOccupancy(ref, service);
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.directions_bus),
                title: Text('${service.code} · ${service.busNo}'),
                subtitle: Text(
                  '${service.from.name.split('(').first.trim()} → '
                  '${service.to.name.split('(').first.trim()}\n'
                  '${occ.passengerLabel}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.grid_view),
                onTap: () {
                  ref.read(selectedServiceProvider.notifier).state = service;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ConductorTripScreen(service: service),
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
