import 'package:flutter/foundation.dart';
import 'package:libsql_dart/libsql_dart.dart';
import '../../../../domain/entities/raw_power_reading.dart';
import '../../../../domain/entities/reconstructed_power_reading.dart';

class TursoPowerDatasource {
  final LibsqlClient _client;

  TursoPowerDatasource({required LibsqlClient client}) : _client = client;

  Future<void> saveRawAndReconstructed({
    required RawPowerReading rawReading,
    required ReconstructedPowerReading reconstructedReading,
    bool syncAfter = true,
  }) async {
    final stmt = await _client.prepare(
      '''INSERT INTO power_readings
         (timestamp, branch_id, raw_power_w, reconstructed_power_w, energy_wh,
          root_total_w, insights, device_id, sequence_id)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)''',
    );

    await stmt.execute(positional: [
      rawReading.timestamp.toIso8601String(),
      rawReading.branchId,
      rawReading.rawPowerW,
      reconstructedReading.reconstructedPowerW,
      reconstructedReading.energyWh,
      rawReading.rootTotalW,
      reconstructedReading.insights,
      rawReading.deviceId,
      rawReading.sequenceId,
    ]);

    debugPrint('Turso: saved branch ${rawReading.branchId} @ ${rawReading.timestamp.toIso8601String()}');

    if (syncAfter) {
      try {
        await _client.sync();
      } catch (_) {}
    }
  }
}
