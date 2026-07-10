import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/storage/ticket_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final repo = await TicketRepository.open();

  runApp(
    ProviderScope(
      overrides: [
        ticketRepositoryProvider.overrideWithValue(repo),
      ],
      child: const GsrtcEtmApp(),
    ),
  );
}
