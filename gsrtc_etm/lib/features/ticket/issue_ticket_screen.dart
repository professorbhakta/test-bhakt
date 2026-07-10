import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';
import 'payment_screen.dart';

class IssueTicketScreen extends ConsumerStatefulWidget {
  const IssueTicketScreen({super.key});

  @override
  ConsumerState<IssueTicketScreen> createState() => _IssueTicketScreenState();
}

class _IssueTicketScreenState extends ConsumerState<IssueTicketScreen> {
  BusStop? _from;
  BusStop? _to;
  int _passengers = 1;

  @override
  Widget build(BuildContext context) {
    final duty = ref.watch(dutySessionProvider)!;
    final stops = duty.route.stops;
    _from ??= stops.first;
    _to ??= stops.length > 1 ? stops[1] : stops.first;

    final fare = duty.route.fareBetween(_from!, _to!, passengers: _passengers);
    final sameStop = _from!.id == _to!.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Issue ticket')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(duty.route.code,
              style: Theme.of(context).textTheme.titleMedium),
          Text(duty.route.name),
          const SizedBox(height: 20),
          DropdownButtonFormField<BusStop>(
            // ignore: deprecated_member_use
            value: _from,
            decoration: const InputDecoration(
              labelText: 'From',
              border: OutlineInputBorder(),
            ),
            items: stops
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
            onChanged: (s) => setState(() => _from = s),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<BusStop>(
            // ignore: deprecated_member_use
            value: _to,
            decoration: const InputDecoration(
              labelText: 'To',
              border: OutlineInputBorder(),
            ),
            items: stops
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
            onChanged: (s) => setState(() => _to = s),
          ),
          const SizedBox(height: 20),
          Text('Passengers', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _passengers > 1
                    ? () => setState(() => _passengers--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '$_passengers',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton.filledTonal(
                onPressed: _passengers < 9
                    ? () => setState(() => _passengers++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Fare', style: TextStyle(fontSize: 18)),
                  Text(
                    sameStop ? '—' : '₹${fare.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
          if (sameStop)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('From and To cannot be the same stop.'),
            ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: sameStop
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(
                          from: _from!,
                          to: _to!,
                          passengers: _passengers,
                          fare: fare,
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.payment),
            label: const Text('Continue to payment'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}
