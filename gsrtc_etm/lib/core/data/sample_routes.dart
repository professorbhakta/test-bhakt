import '../models/models.dart';

/// Demo GSRTC-style routes (sample data — not official).
final sampleRoutes = <BusRoute>[
  BusRoute(
    id: 'r1',
    code: 'AHM-VAD',
    name: 'Ahmedabad → Vadodara',
    farePerKm: 1.2,
    stops: const [
      BusStop(id: 's1', name: 'Geeta Mandir', km: 0),
      BusStop(id: 's2', name: 'Naroda', km: 12),
      BusStop(id: 's3', name: 'Nadiad', km: 55),
      BusStop(id: 's4', name: 'Anand', km: 75),
      BusStop(id: 's5', name: 'Vadodara Central', km: 110),
    ],
  ),
  BusRoute(
    id: 'r2',
    code: 'AHM-RJKT',
    name: 'Ahmedabad → Rajkot',
    farePerKm: 1.15,
    stops: const [
      BusStop(id: 's1', name: 'Geeta Mandir', km: 0),
      BusStop(id: 's2', name: 'Sanand', km: 28),
      BusStop(id: 's3', name: 'Viramgam', km: 65),
      BusStop(id: 's4', name: 'Surendranagar', km: 125),
      BusStop(id: 's5', name: 'Rajkot ST', km: 215),
    ],
  ),
  BusRoute(
    id: 'r3',
    code: 'SRT-BHV',
    name: 'Surat → Bhavnagar',
    farePerKm: 1.1,
    stops: const [
      BusStop(id: 's1', name: 'Surat Central', km: 0),
      BusStop(id: 's2', name: 'Bharuch', km: 70),
      BusStop(id: 's3', name: 'Ankleshwar', km: 85),
      BusStop(id: 's4', name: 'Bhavnagar ST', km: 210),
    ],
  ),
];
