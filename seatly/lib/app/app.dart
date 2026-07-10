import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/conductor/conductor_home_screen.dart';
import '../features/passenger/passenger_home_screen.dart';
import 'providers.dart';

class SeatlyApp extends ConsumerWidget {
  const SeatlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(appRoleProvider);

    return MaterialApp(
      title: 'Seatly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F6B4C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F6B4C),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: Scaffold(
        body: role == AppRole.passenger
            ? const PassengerHomeScreen()
            : const ConductorHomeScreen(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: role == AppRole.passenger ? 0 : 1,
          onDestinationSelected: (i) {
            ref.read(appRoleProvider.notifier).state =
                i == 0 ? AppRole.passenger : AppRole.conductor;
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Passenger',
            ),
            NavigationDestination(
              icon: Icon(Icons.badge_outlined),
              selectedIcon: Icon(Icons.badge),
              label: 'Conductor',
            ),
          ],
        ),
      ),
    );
  }
}
