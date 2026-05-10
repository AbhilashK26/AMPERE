import 'package:flutter/foundation.dart';
import 'package:libsql_dart/libsql_dart.dart';
import '../../features/power_monitoring/data/datasources/turso_power_datasource.dart';
import 'mock_raw_readings.dart';
import 'mock_reconstructed_readings.dart';

/// Pushes mock readings to ampere-db, inserting only the rows whose
/// sequence_id is not already present. This handles partial seedings from
/// previous runs (e.g. app killed mid-seed) without creating duplicates.
Future<void> seedMockData(LibsqlClient client) async {
  try {
    final seqStmt = await client.prepare(
      "SELECT sequence_id FROM power_readings WHERE device_id = 'home-01'",
    );
    final rows = await seqStmt.query();

    final existing = <int>{};
    for (final row in rows) {
      final v = row['sequence_id'];
      if (v is int) {
        existing.add(v);
      } else if (v is BigInt) {
        existing.add(v.toInt());
      }
    }

    final missing = <int>[];
    for (var i = 0; i < mockRawReadings.length; i++) {
      final sid = mockRawReadings[i].sequenceId ?? (i + 1);
      if (!existing.contains(sid)) missing.add(i);
    }

    if (missing.isEmpty) {
      debugPrint(
          'Seeder: all ${mockRawReadings.length} records already present — skipping');
      return;
    }

    debugPrint('Seeder: inserting ${missing.length} missing record(s)...');
    final datasource = TursoPowerDatasource(client: client);

    for (final i in missing) {
      await datasource.saveRawAndReconstructed(
        rawReading: mockRawReadings[i],
        reconstructedReading: mockReconstructedReadings[i],
        syncAfter: false,
      );
    }

    // Single sync after all inserts instead of one per row
    try {
      await client.sync();
    } catch (e) {
      debugPrint('Seeder: sync error (local writes still committed) — $e');
    }

    debugPrint(
        'Seeder: done — ${missing.length} record(s) written to power_readings');
  } catch (e) {
    debugPrint('Seeder: failed — $e');
  }
}
