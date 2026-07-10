import 'package:flutter_test/flutter_test.dart';
import 'package:gsrtc_etm/core/data/sample_routes.dart';
import 'package:gsrtc_etm/core/models/models.dart';

void main() {
  test('fareBetween applies distance and passenger count', () {
    final route = sampleRoutes.first;
    final from = route.stops.first;
    final to = route.stops.last;
    final fare1 = route.fareBetween(from, to);
    final fare2 = route.fareBetween(from, to, passengers: 2);
    expect(fare1 > 0, isTrue);
    expect(fare2, fare1 * 2);
  });

  test('Ticket JSON round-trip', () {
    final ticket = Ticket(
      id: '1',
      ticketNo: 'ST202600001',
      routeId: 'r1',
      routeCode: 'AHM-VAD',
      fromStop: 'Geeta Mandir',
      toStop: 'Vadodara Central',
      passengers: 1,
      fare: 132,
      paymentMode: PaymentMode.upiQr,
      issuedAt: DateTime(2026, 7, 10, 15, 0),
      conductorId: 'C1001',
      upiRef: 'UPIABCD1234',
    );
    final restored = Ticket.fromJson(ticket.toJson());
    expect(restored.ticketNo, ticket.ticketNo);
    expect(restored.paymentMode, PaymentMode.upiQr);
    expect(restored.fare, 132);
  });
}
