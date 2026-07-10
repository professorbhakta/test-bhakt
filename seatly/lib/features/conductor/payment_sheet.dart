import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/models/models.dart';

Future<PaymentMode?> showPaymentSheet(
  BuildContext context, {
  required String title,
}) {
  return showModalBottomSheet<PaymentMode>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Payment starts after seat / standing selection'),
            const SizedBox(height: 16),
            Center(
              child: QrImageView(
                data: 'upi://pay?pa=seatly.demo@upi&pn=Seatly&am=1&cu=INR',
                size: 160,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Demo UPI QR — not a live merchant',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, PaymentMode.upiQr),
              icon: const Icon(Icons.qr_code_2),
              label: const Text('Confirm UPI paid'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(ctx, PaymentMode.cash),
              icon: const Icon(Icons.payments),
              label: const Text('Confirm cash received'),
            ),
          ],
        ),
      );
    },
  );
}
