import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app/app.dart';
import 'core/database/turso_client.dart';
import 'core/mock/mock_seeder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  // Initialise Turso embedded-replica client once so the same instance is
  // shared between the seeder and the rest of the app via provider override.
  final client = await initTursoClient();
  await seedMockData(client);

  runApp(
    ProviderScope(
      overrides: [
        // Inject the already-initialised client so the app never opens a
        // second connection to the same local SQLite file.
        tursoClientProvider.overrideWith((_) async => client),
      ],
      child: const AmpereApp(),
    ),
  );
}