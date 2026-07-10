import '../models/models.dart';

const stations = <Station>[
  Station(id: 'ahm', name: 'Ahmedabad (Geeta Mandir)'),
  Station(id: 'ndd', name: 'Nadiad'),
  Station(id: 'and', name: 'Anand'),
  Station(id: 'vad', name: 'Vadodara Central'),
  Station(id: 'srt', name: 'Surat Central'),
  Station(id: 'rjk', name: 'Rajkot ST'),
];

Station stationById(String id) => stations.firstWhere((s) => s.id == id);

List<BusService> buildSampleServices({DateTime? now}) {
  final base = now ?? DateTime.now();
  DateTime t(int addMinutes) => base.add(Duration(minutes: addMinutes));

  return [
    BusService(
      id: 'svc1',
      code: 'EXP-1101',
      name: 'Gurjarnagri Express',
      from: stationById('ahm'),
      to: stationById('vad'),
      departAt: t(25),
      arriveAt: t(145),
      seatCapacity: 40,
      fare: 180,
      busNo: 'GJ-01-ST-4521',
    ),
    BusService(
      id: 'svc2',
      code: 'SLP-2204',
      name: 'Sleeper Deluxe',
      from: stationById('ahm'),
      to: stationById('rjk'),
      departAt: t(55),
      arriveAt: t(320),
      seatCapacity: 30,
      fare: 420,
      busNo: 'GJ-03-ST-8890',
    ),
    BusService(
      id: 'svc3',
      code: 'EXP-3302',
      name: 'Express',
      from: stationById('vad'),
      to: stationById('srt'),
      departAt: t(40),
      arriveAt: t(160),
      seatCapacity: 40,
      fare: 150,
      busNo: 'GJ-06-ST-2211',
    ),
    BusService(
      id: 'svc4',
      code: 'EXP-1108',
      name: 'Volvo AC',
      from: stationById('ahm'),
      to: stationById('vad'),
      departAt: t(90),
      arriveAt: t(200),
      seatCapacity: 36,
      fare: 350,
      busNo: 'GJ-01-ST-9001',
    ),
  ];
}

/// Demo confirmed booking so passenger can unlock live track.
const demoConfirmedBooking = ConfirmedBooking(
  pnr: 'ST9X2K1',
  serviceId: 'svc1',
  seatLabel: '12A',
  passengerName: 'Demo Passenger',
);

/// Seat layout labels for a 2x2 coach demo.
List<String> defaultSeatLabels({required int capacity}) {
  final labels = <String>[];
  var n = 0;
  var row = 1;
  while (n < capacity) {
    for (final col in ['A', 'B', 'C', 'D']) {
      if (n >= capacity) break;
      labels.add('$row$col');
      n++;
    }
    row++;
  }
  return labels;
}
