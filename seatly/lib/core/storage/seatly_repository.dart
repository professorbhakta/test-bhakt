import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../data/sample_data.dart';
import '../models/models.dart';

const _ticketBox = 'seatly_tickets';
const _seatBox = 'seatly_seats';
const _standingBox = 'seatly_standing';

class SeatlyRepository {
  SeatlyRepository(this._tickets, this._seats, this._standing);

  final Box<dynamic> _tickets;
  final Box<dynamic> _seats;
  final Box<dynamic> _standing;
  static const _uuid = Uuid();

  static Future<SeatlyRepository> open() async {
    final tickets = await Hive.openBox<dynamic>(_ticketBox);
    final seats = await Hive.openBox<dynamic>(_seatBox);
    final standing = await Hive.openBox<dynamic>(_standingBox);
    final repo = SeatlyRepository(tickets, seats, standing);
    await repo._ensureSeedSeats();
    return repo;
  }

  String _seatKey(String serviceId, String seat) => '$serviceId::$seat';

  Future<void> _ensureSeedSeats() async {
    for (final service in buildSampleServices()) {
      final labels = defaultSeatLabels(capacity: service.seatCapacity);
      for (final label in labels) {
        final key = _seatKey(service.id, label);
        if (!_seats.containsKey(key)) {
          // Seed a few online booked seats on svc1
          final online = service.id == 'svc1' &&
              (label == '12A' || label == '12B' || label == '1A');
          await _seats.put(
            key,
            online ? SeatState.onlineBooked.name : SeatState.free.name,
          );
        }
      }
      if (!_standing.containsKey(service.id)) {
        await _standing.put(service.id, 0);
      }
    }
  }

  Map<String, SeatState> seatsFor(String serviceId) {
    final result = <String, SeatState>{};
    for (final key in _seats.keys) {
      final k = key.toString();
      if (!k.startsWith('$serviceId::')) continue;
      final seat = k.split('::').last;
      result[seat] = SeatState.values.byName(_seats.get(key) as String);
    }
    return result;
  }

  int standingFor(String serviceId) =>
      (_standing.get(serviceId) as int?) ?? 0;

  TripOccupancy occupancyFor(BusService service) {
    final seats = seatsFor(service.id);
    final seated = seats.values
        .where((s) => s == SeatState.occupied || s == SeatState.onlineBooked)
        .length;
    return TripOccupancy(
      serviceId: service.id,
      seated: seated,
      standing: standingFor(service.id),
      capacity: service.seatCapacity,
    );
  }

  List<IssuedTicket> allTickets() {
    return _tickets.values
        .map((e) => IssuedTicket.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
  }

  Future<IssuedTicket> issueSeatTicket({
    required BusService service,
    required String seatLabel,
    required PaymentMode paymentMode,
    String? upiRef,
  }) async {
    final key = _seatKey(service.id, seatLabel);
    final state = SeatState.values.byName(
      (_seats.get(key) as String?) ?? SeatState.free.name,
    );
    if (state != SeatState.free) {
      throw StateError('Seat $seatLabel is not free');
    }

    await _seats.put(key, SeatState.occupied.name);
    return _saveTicket(
      service: service,
      kind: TicketKind.seated,
      seatLabel: seatLabel,
      paymentMode: paymentMode,
      upiRef: upiRef,
    );
  }

  Future<IssuedTicket> issueStandingTicket({
    required BusService service,
    required PaymentMode paymentMode,
    String? upiRef,
  }) async {
    final occ = occupancyFor(service);
    if (!occ.seatsFull) {
      throw StateError('Seats still available — sell a seat ticket first');
    }
    final current = standingFor(service.id);
    await _standing.put(service.id, current + 1);
    return _saveTicket(
      service: service,
      kind: TicketKind.standing,
      seatLabel: null,
      paymentMode: paymentMode,
      upiRef: upiRef,
    );
  }

  Future<IssuedTicket> _saveTicket({
    required BusService service,
    required TicketKind kind,
    required String? seatLabel,
    required PaymentMode paymentMode,
    String? upiRef,
  }) async {
    final now = DateTime.now();
    final seq = (_tickets.length + 1).toString().padLeft(5, '0');
    final ticket = IssuedTicket(
      id: _uuid.v4(),
      ticketNo: 'SL$seq',
      serviceId: service.id,
      serviceCode: service.code,
      fromName: service.from.name,
      toName: service.to.name,
      kind: kind,
      seatLabel: seatLabel,
      fare: service.fare,
      paymentMode: paymentMode,
      issuedAt: now,
      upiRef: upiRef,
    );
    await _tickets.put(ticket.id, ticket.toJson());
    return ticket;
  }
}
