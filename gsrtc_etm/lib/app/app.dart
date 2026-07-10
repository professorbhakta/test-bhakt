import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/duty/duty_setup_screen.dart';
import '../features/home/home_screen.dart';
import 'providers.dart';

class GsrtcEtmApp extends ConsumerWidget {
  const GsrtcEtmApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duty = ref.watch(dutySessionProvider);

    return MaterialApp(
      title: 'GSRTC ETM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B5CAB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B5CAB),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: duty == null ? const DutySetupScreen() : const HomeScreen(),
    );
  }
}
