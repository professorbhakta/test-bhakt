import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/sample_data.dart';
import '../core/models/models.dart';
import '../core/storage/seatly_repository.dart';

final seatlyRepositoryProvider = Provider<SeatlyRepository>((ref) {
  throw UnimplementedError('SeatlyRepository must be overridden');
});

final servicesProvider = Provider<List<BusService>>((ref) {
  return buildSampleServices();
});

final appRoleProvider = StateProvider<AppRole>((ref) => AppRole.passenger);

enum AppRole { passenger, conductor }

final selectedServiceProvider = StateProvider<BusService?>((ref) => null);

final occupancyTickProvider = StateProvider<int>((ref) => 0);

TripOccupancy watchOccupancy(WidgetRef ref, BusService service) {
  ref.watch(occupancyTickProvider);
  return ref.read(seatlyRepositoryProvider).occupancyFor(service);
}

Map<String, SeatState> watchSeats(WidgetRef ref, String serviceId) {
  ref.watch(occupancyTickProvider);
  return ref.read(seatlyRepositoryProvider).seatsFor(serviceId);
}

final ticketsProvider =
    StateNotifierProvider<TicketsNotifier, List<IssuedTicket>>((ref) {
  return TicketsNotifier(ref.watch(seatlyRepositoryProvider));
});

class TicketsNotifier extends StateNotifier<List<IssuedTicket>> {
  TicketsNotifier(this._repo) : super(_repo.allTickets());

  final SeatlyRepository _repo;

  void refresh() => state = _repo.allTickets();

  Future<IssuedTicket> issueSeat({
    required BusService service,
    required String seatLabel,
    required PaymentMode mode,
    String? upiRef,
  }) async {
    final t = await _repo.issueSeatTicket(
      service: service,
      seatLabel: seatLabel,
      paymentMode: mode,
      upiRef: upiRef,
    );
    refresh();
    return t;
  }

  Future<IssuedTicket> issueStanding({
    required BusService service,
    required PaymentMode mode,
    String? upiRef,
  }) async {
    final t = await _repo.issueStandingTicket(
      service: service,
      paymentMode: mode,
      upiRef: upiRef,
    );
    refresh();
    return t;
  }
}

final confirmedBookingProvider = StateProvider<ConfirmedBooking?>((ref) {
  // Demo: start with a confirmed booking so track can be demoed.
  return demoConfirmedBooking;
});
