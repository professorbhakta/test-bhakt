enum PaymentMode { cash, upiQr }

enum TicketKind { seated, standing }

enum SeatState { free, occupied, onlineBooked }

class Station {
  const Station({required this.id, required this.name});
  final String id;
  final String name;
}

class BusService {
  const BusService({
    required this.id,
    required this.code,
    required this.name,
    required this.from,
    required this.to,
    required this.departAt,
    required this.arriveAt,
    required this.seatCapacity,
    required this.fare,
    this.busNo = 'GJ-01-ST-1001',
  });

  final String id;
  final String code;
  final String name;
  final Station from;
  final Station to;
  final DateTime departAt;
  final DateTime arriveAt;
  final int seatCapacity;
  final double fare;
  final String busNo;
}

class TripOccupancy {
  const TripOccupancy({
    required this.serviceId,
    required this.seated,
    required this.standing,
    required this.capacity,
  });

  final String serviceId;
  final int seated;
  final int standing;
  final int capacity;

  int get seatsLeft => (capacity - seated).clamp(0, capacity);
  bool get seatsFull => seated >= capacity;
  int get totalOnBoard => seated + standing;

  String get passengerLabel {
    if (!seatsFull && standing == 0) {
      return '$seatsLeft seats left';
    }
    if (seatsFull && standing == 0) {
      return 'Seats full';
    }
    if (seatsFull) {
      return 'Seats full · $standing standing';
    }
    return '$seatsLeft seats · $standing standing';
  }
}

class IssuedTicket {
  IssuedTicket({
    required this.id,
    required this.ticketNo,
    required this.serviceId,
    required this.serviceCode,
    required this.fromName,
    required this.toName,
    required this.kind,
    required this.fare,
    required this.paymentMode,
    required this.issuedAt,
    this.seatLabel,
    this.upiRef,
  });

  final String id;
  final String ticketNo;
  final String serviceId;
  final String serviceCode;
  final String fromName;
  final String toName;
  final TicketKind kind;
  final String? seatLabel;
  final double fare;
  final PaymentMode paymentMode;
  final DateTime issuedAt;
  final String? upiRef;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticketNo': ticketNo,
        'serviceId': serviceId,
        'serviceCode': serviceCode,
        'fromName': fromName,
        'toName': toName,
        'kind': kind.name,
        'seatLabel': seatLabel,
        'fare': fare,
        'paymentMode': paymentMode.name,
        'issuedAt': issuedAt.toIso8601String(),
        'upiRef': upiRef,
      };

  factory IssuedTicket.fromJson(Map<String, dynamic> json) {
    return IssuedTicket(
      id: json['id'] as String,
      ticketNo: json['ticketNo'] as String,
      serviceId: json['serviceId'] as String,
      serviceCode: json['serviceCode'] as String,
      fromName: json['fromName'] as String,
      toName: json['toName'] as String,
      kind: TicketKind.values.byName(json['kind'] as String),
      seatLabel: json['seatLabel'] as String?,
      fare: (json['fare'] as num).toDouble(),
      paymentMode: PaymentMode.values.byName(json['paymentMode'] as String),
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      upiRef: json['upiRef'] as String?,
    );
  }
}

/// Demo: passenger has a confirmed online seat → can track.
class ConfirmedBooking {
  const ConfirmedBooking({
    required this.pnr,
    required this.serviceId,
    required this.seatLabel,
    required this.passengerName,
  });

  final String pnr;
  final String serviceId;
  final String seatLabel;
  final String passengerName;
}
