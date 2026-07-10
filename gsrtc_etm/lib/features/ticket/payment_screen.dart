import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/models/models.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({
    super.key,
    required this.from,
    required this.to,
    required this.passengers,
    required this.fare,
  });

  final BusStop from;
  final BusStop to;
  final int passengers;
  final double fare;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMode _mode = PaymentMode.cash;
  bool _busy = false;
  late final String _upiPayload;

  @override
  void initState() {
    super.initState();
    // Simulated UPI intent string (demo — not a real merchant VPA settlement)
    final amount = widget.fare.toStringAsFixed(2);
    _upiPayload =
        'upi://pay?pa=gsrtc.demo@upi&pn=GSRTC%20ETM%20Demo&am=$amount&cu=INR&tn=Bus%20Ticket';
  }

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();

    final duty = ref.read(dutySessionProvider)!;
    final upiRef =
        _mode == PaymentMode.upiQr ? 'UPI${const Uuid().v4().substring(0, 8).toUpperCase()}' : null;

    // Simulate network confirm for UPI
    if (_mode == PaymentMode.upiQr) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }

    final ticket = await ref.read(ticketsProvider.notifier).issue(
          routeId: duty.route.id,
          routeCode: duty.route.code,
          fromStop: widget.from.name,
          toStop: widget.to.name,
          passengers: widget.passengers,
          fare: widget.fare,
          paymentMode: _mode,
          conductorId: duty.conductorId,
          upiRef: upiRef,
        );

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Ticket issued'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No: ${ticket.ticketNo}'),
            Text('${ticket.fromStop} → ${ticket.toStop}'),
            Text('Pax: ${ticket.passengers}'),
            Text('Fare: ₹${ticket.fare.toStringAsFixed(0)}'),
            Text(
              'Pay: ${ticket.paymentMode == PaymentMode.cash ? 'Cash' : 'UPI'}',
            ),
            if (ticket.upiRef != null) Text('Ref: ${ticket.upiRef}'),
            Text(DateFormat('dd MMM yyyy, h:mm a').format(ticket.issuedAt)),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text('${widget.from.name} → ${widget.to.name}'),
              subtitle: Text('${widget.passengers} passenger(s)'),
              trailing: Text(
                '₹${widget.fare.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Payment mode', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<PaymentMode>(
            segments: const [
              ButtonSegment(
                value: PaymentMode.cash,
                label: Text('Cash'),
                icon: Icon(Icons.payments),
              ),
              ButtonSegment(
                value: PaymentMode.upiQr,
                label: Text('UPI QR'),
                icon: Icon(Icons.qr_code_2),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 24),
          if (_mode == PaymentMode.cash)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(Icons.payments, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Collect ₹${widget.fare.toStringAsFixed(0)} cash',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text('Confirm after receiving cash from passenger.'),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Scan to pay ₹${widget.fare.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: _upiPayload,
                      size: 220,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Demo QR — simulates conductor ETM UPI flow.\n'
                      'Not a live GSRTC merchant settlement.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _busy ? null : _confirm,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(
              _mode == PaymentMode.cash
                  ? 'Confirm cash received'
                  : 'Confirm UPI paid',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}
