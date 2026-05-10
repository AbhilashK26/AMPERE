import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libsql_dart/libsql_dart.dart';
import 'package:path_provider/path_provider.dart';

/// Initialises the libSQL client.
///
/// When TURSO_DATABASE_URL and TURSO_AUTH_TOKEN are present in .env the client
/// runs in *embedded-replica* mode: a local SQLite file that auto-syncs with
/// the Turso cloud database every 300 seconds (5 minutes).
/// Without credentials it falls back to a local-only SQLite file so the app
/// still works offline during development.
Future<LibsqlClient> initTursoClient() async {
  final dir = await getApplicationCacheDirectory();
  final dbPath = '${dir.path}/ampere_local.db';

  final syncUrl = dotenv.env['TURSO_DATABASE_URL'] ?? '';
  final authToken = dotenv.env['TURSO_AUTH_TOKEN'] ?? '';

  final LibsqlClient client;

  if (syncUrl.isNotEmpty && authToken.isNotEmpty) {
    client = LibsqlClient(dbPath)
      ..authToken = authToken
      ..syncUrl = syncUrl
      ..syncIntervalSeconds = 300
      ..readYourWrites = true;
    debugPrint('Turso: embedded replica mode (local + cloud sync)');
  } else {
    client = LibsqlClient(dbPath);
    debugPrint('Turso: local-only SQLite (no credentials configured)');
  }

  await client.connect();
  debugPrint('Turso: connected to ampere-db');
  return client;
}

final tursoClientProvider = FutureProvider<LibsqlClient>(
  (_) => initTursoClient(),
);
