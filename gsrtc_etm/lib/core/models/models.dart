enum PaymentMode { cash, upiQr }

enum TicketStatus { issued, cancelled }

class BusStop {
  const BusStop({required this.id, required this.name, required this.km});

  final String id;
  final String name;
  final int km;
}

class BusRoute {
  const BusRoute({
    required this.id,
    required this.code,
    required this.name,
    required this.stops,
    required this.farePerKm,
  });

  final String id;
  final String code;
  final String name;
  final List<BusStop> stops;
  final double farePerKm;

  double fareBetween(BusStop from, BusStop to, {int passengers = 1}) {
    final distance = (to.km - from.km).abs();
    final base = distance * farePerKm;
    // Minimum fare floor like ST buses
    final perHead = base < 10 ? 10.0 : base.roundToDouble();
    return perHead * passengers;
  }
}

class Ticket {
  Ticket({
    required this.id,
    required this.ticketNo,
    required this.routeId,
    required this.routeCode,
    required this.fromStop,
    required this.toStop,
    required this.passengers,
    required this.fare,
    required this.paymentMode,
    required this.issuedAt,
    required this.conductorId,
    this.status = TicketStatus.issued,
    this.upiRef,
  });

  final String id;
  final String ticketNo;
  final String routeId;
  final String routeCode;
  final String fromStop;
  final String toStop;
  final int passengers;
  final double fare;
  final PaymentMode paymentMode;
  final DateTime issuedAt;
  final String conductorId;
  final TicketStatus status;
  final String? upiRef;

  Ticket copyWith({TicketStatus? status}) {
    return Ticket(
      id: id,
      ticketNo: ticketNo,
      routeId: routeId,
      routeCode: routeCode,
      fromStop: fromStop,
      toStop: toStop,
      passengers: passengers,
      fare: fare,
      paymentMode: paymentMode,
      issuedAt: issuedAt,
      conductorId: conductorId,
      status: status ?? this.status,
      upiRef: upiRef,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticketNo': ticketNo,
        'routeId': routeId,
        'routeCode': routeCode,
        'fromStop': fromStop,
        'toStop': toStop,
        'passengers': passengers,
        'fare': fare,
        'paymentMode': paymentMode.name,
        'issuedAt': issuedAt.toIso8601String(),
        'conductorId': conductorId,
        'status': status.name,
        'upiRef': upiRef,
      };

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] as String,
      ticketNo: json['ticketNo'] as String,
      routeId: json['routeId'] as String,
      routeCode: json['routeCode'] as String,
      fromStop: json['fromStop'] as String,
      toStop: json['toStop'] as String,
      passengers: json['passengers'] as int,
      fare: (json['fare'] as num).toDouble(),
      paymentMode: PaymentMode.values.byName(json['paymentMode'] as String),
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      conductorId: json['conductorId'] as String,
      status: TicketStatus.values.byName(json['status'] as String),
      upiRef: json['upiRef'] as String?,
    );
  }
}

class DutySession {
  const DutySession({
    required this.conductorId,
    required this.conductorName,
    required this.route,
    required this.busNo,
    required this.startedAt,
  });

  final String conductorId;
  final String conductorName;
  final BusRoute route;
  final String busNo;
  final DateTime startedAt;
}
