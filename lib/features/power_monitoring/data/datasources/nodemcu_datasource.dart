import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../../../core/mock/mock_raw_readings.dart';
import '../../../../domain/entities/raw_power_reading.dart';

class NodeMcuDatasource {
  // Loaded once from .env; set NODEMCU_IP before switching to real hardware.
  static String get _baseUrl => 'http://${dotenv.env['NODEMCU_IP']}';

  int _mockIndex = 0;

  /// Returns the next raw reading from NodeMCU via GET /data.
  ///
  /// Mock mode is active until NODEMCU_IP is set and the real path is
  /// uncommented below. Cycles through [mockRawReadings] indefinitely.
  Future<RawPowerReading> fetchReading() async {
    // ── Mock path (active) ────────────────────────────────────────────────────
    debugPrint('NodeMcuDatasource: mock reading #$_mockIndex');
    final reading = mockRawReadings[_mockIndex % mockRawReadings.length];
    _mockIndex++;
    return reading;

    // ── Real path — uncomment when NodeMCU is on the network ─────────────────
    // final uri = Uri.parse('$_baseUrl/data');
    // final response = await http.get(uri).timeout(const Duration(seconds: 5));
    // if (response.statusCode != 200) {
    //   throw Exception('NodeMCU /data returned ${response.statusCode}');
    // }
    // final json = jsonDecode(response.body) as Map<String, dynamic>;
    // return RawPowerReading(
    //   deviceId:     json['device_id']   as String,
    //   timestamp:    DateTime.parse(json['timestamp'] as String),
    //   branchId:     json['branch_id']   as int,
    //   rawPowerW:    (json['raw_power_w']   as num).toDouble(),
    //   rootTotalW:   json['root_total_w'] != null
    //                     ? (json['root_total_w'] as num).toDouble()
    //                     : null,
    //   dwellSeconds: (json['dwell_seconds'] as num).toDouble(),
    //   sequenceId:   json['sequence_id'] as int?,
    // );
  }
}
