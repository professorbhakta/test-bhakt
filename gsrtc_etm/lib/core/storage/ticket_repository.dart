import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';

const _boxName = 'tickets';

class TicketRepository {
  TicketRepository(this._box);

  final Box<dynamic> _box;
  static const _uuid = Uuid();

  static Future<TicketRepository> open() async {
    final box = await Hive.openBox<dynamic>(_boxName);
    return TicketRepository(box);
  }

  List<Ticket> getAll() {
    return _box.values
        .map((e) => Ticket.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
  }

  List<Ticket> getToday() {
    final now = DateTime.now();
    return getAll().where((t) {
      return t.issuedAt.year == now.year &&
          t.issuedAt.month == now.month &&
          t.issuedAt.day == now.day &&
          t.status == TicketStatus.issued;
    }).toList();
  }

  Future<Ticket> issue({
    required String routeId,
    required String routeCode,
    required String fromStop,
    required String toStop,
    required int passengers,
    required double fare,
    required PaymentMode paymentMode,
    required String conductorId,
    String? upiRef,
  }) async {
    final now = DateTime.now();
    final seq = (_box.length + 1).toString().padLeft(5, '0');
    final ticket = Ticket(
      id: _uuid.v4(),
      ticketNo: 'ST${now.year}$seq',
      routeId: routeId,
      routeCode: routeCode,
      fromStop: fromStop,
      toStop: toStop,
      passengers: passengers,
      fare: fare,
      paymentMode: paymentMode,
      issuedAt: now,
      conductorId: conductorId,
      upiRef: upiRef,
    );
    await _box.put(ticket.id, ticket.toJson());
    return ticket;
  }

  Future<void> cancel(String id) async {
    final raw = _box.get(id);
    if (raw == null) return;
    final ticket = Ticket.fromJson(Map<String, dynamic>.from(raw as Map));
    await _box.put(id, ticket.copyWith(status: TicketStatus.cancelled).toJson());
  }

  double todayCashTotal() {
    return getToday()
        .where((t) => t.paymentMode == PaymentMode.cash)
        .fold(0.0, (sum, t) => sum + t.fare);
  }

  double todayUpiTotal() {
    return getToday()
        .where((t) => t.paymentMode == PaymentMode.upiQr)
        .fold(0.0, (sum, t) => sum + t.fare);
  }

  double todayTotal() => todayCashTotal() + todayUpiTotal();
}
