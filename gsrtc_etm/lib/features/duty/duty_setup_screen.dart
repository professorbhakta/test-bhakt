import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';

class DutySetupScreen extends ConsumerStatefulWidget {
  const DutySetupScreen({super.key});

  @override
  ConsumerState<DutySetupScreen> createState() => _DutySetupScreenState();
}

class _DutySetupScreenState extends ConsumerState<DutySetupScreen> {
  final _nameCtrl = TextEditingController(text: 'Conductor');
  final _idCtrl = TextEditingController(text: 'C1001');
  final _busCtrl = TextEditingController(text: 'GJ-01-ST-4521');
  BusRoute? _route;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _busCtrl.dispose();
    super.dispose();
  }

  void _start() {
    final routes = ref.read(sampleRoutesProvider);
    final route = _route ?? routes.first;
    if (_idCtrl.text.trim().isEmpty || _busCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter conductor ID and bus number')),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    ref.read(dutySessionProvider.notifier).startDuty(
          conductorId: _idCtrl.text.trim(),
          conductorName: _nameCtrl.text.trim().isEmpty
              ? 'Conductor'
              : _nameCtrl.text.trim(),
          route: route,
          busNo: _busCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(sampleRoutesProvider);
    _route ??= routes.first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 24),
            Icon(Icons.directions_bus,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              'GSRTC ETM',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Conductor ticketing demo (offline)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _idCtrl,
              decoration: const InputDecoration(
                labelText: 'Conductor ID',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Conductor name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _busCtrl,
              decoration: const InputDecoration(
                labelText: 'Bus number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.directions_bus_outlined),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<BusRoute>(
              // ignore: deprecated_member_use
              value: _route,
              decoration: const InputDecoration(
                labelText: 'Duty route',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.route),
              ),
              items: routes
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text('${r.code} · ${r.name}'),
                    ),
                  )
                  .toList(),
              onChanged: (r) => setState(() => _route = r),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start duty'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Demo only — not affiliated with GSRTC. '
              'Payments are simulated locally.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
