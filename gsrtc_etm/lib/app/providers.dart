import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/sample_routes.dart';
import '../core/models/models.dart';
import '../core/storage/ticket_repository.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  throw UnimplementedError('TicketRepository must be overridden at startup');
});

final dutySessionProvider =
    StateNotifierProvider<DutySessionNotifier, DutySession?>((ref) {
  return DutySessionNotifier();
});

class DutySessionNotifier extends StateNotifier<DutySession?> {
  DutySessionNotifier() : super(null);

  void startDuty({
    required String conductorId,
    required String conductorName,
    required BusRoute route,
    required String busNo,
  }) {
    state = DutySession(
      conductorId: conductorId,
      conductorName: conductorName,
      route: route,
      busNo: busNo,
      startedAt: DateTime.now(),
    );
  }

  void endDuty() => state = null;
}

final ticketsProvider =
    StateNotifierProvider<TicketsNotifier, List<Ticket>>((ref) {
  return TicketsNotifier(ref.watch(ticketRepositoryProvider));
});

class TicketsNotifier extends StateNotifier<List<Ticket>> {
  TicketsNotifier(this._repo) : super(_repo.getAll());

  final TicketRepository _repo;

  void refresh() => state = _repo.getAll();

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
    final ticket = await _repo.issue(
      routeId: routeId,
      routeCode: routeCode,
      fromStop: fromStop,
      toStop: toStop,
      passengers: passengers,
      fare: fare,
      paymentMode: paymentMode,
      conductorId: conductorId,
      upiRef: upiRef,
    );
    refresh();
    return ticket;
  }

  Future<void> cancel(String id) async {
    await _repo.cancel(id);
    refresh();
  }

  List<Ticket> get today => _repo.getToday();
  double get todayCash => _repo.todayCashTotal();
  double get todayUpi => _repo.todayUpiTotal();
  double get todayTotal => _repo.todayTotal();
}

final sampleRoutesProvider = Provider<List<BusRoute>>((ref) => sampleRoutes);
