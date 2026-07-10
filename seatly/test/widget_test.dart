import 'package:flutter_test/flutter_test.dart';
import 'package:seatly/core/models/models.dart';

void main() {
  test('occupancy label shows standing when seats full', () {
    const occ = TripOccupancy(
      serviceId: 'svc1',
      seated: 40,
      standing: 5,
      capacity: 40,
    );
    expect(occ.seatsFull, isTrue);
    expect(occ.passengerLabel, 'Seats full · 5 standing');
  });

  test('ticket JSON round-trip', () {
    final t = IssuedTicket(
      id: '1',
      ticketNo: 'SL00001',
      serviceId: 'svc1',
      serviceCode: 'EXP-1101',
      fromName: 'A',
      toName: 'B',
      kind: TicketKind.standing,
      fare: 180,
      paymentMode: PaymentMode.cash,
      issuedAt: DateTime(2026, 7, 10),
    );
    final r = IssuedTicket.fromJson(t.toJson());
    expect(r.kind, TicketKind.standing);
    expect(r.ticketNo, 'SL00001');
  });
}
