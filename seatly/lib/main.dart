import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/storage/seatly_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final repo = await SeatlyRepository.open();

  runApp(
    ProviderScope(
      overrides: [
        seatlyRepositoryProvider.overrideWithValue(repo),
      ],
      child: const SeatlyApp(),
    ),
  );
}
