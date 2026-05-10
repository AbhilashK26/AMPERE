import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../domain/entities/raw_power_reading.dart';
import '../../../../domain/entities/reconstructed_power_reading.dart';

class HfReconstructionApi {
  Future<ReconstructedPowerReading> reconstruct(RawPowerReading raw) async {
    final endpoint = dotenv.env['HF_RECONSTRUCT_ENDPOINT'] ?? '';
    
    // Convert RawPowerReading to JSON
    final payload = {
      "device_id": raw.deviceId,
      "timestamp": raw.timestamp.toIso8601String(),
      "branch_id": raw.branchId,
      "raw_power_w": raw.rawPowerW,
      "root_total_w": raw.rootTotalW,
      "dwell_seconds": raw.dwellSeconds
    };

    try {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        return ReconstructedPowerReading(
          deviceId: raw.deviceId, // Ensure deviceId is passed along
          branchId: data['branch_id'],
          timestamp: DateTime.parse(data['timestamp']),
          rawPowerW: raw.rawPowerW, // passed from raw
          reconstructedPowerW: data['reconstructed_power_w']?.toDouble(),
          energyWh: data['energy_wh']?.toDouble(),
          insights: data['insights'],
          confidence: data['confidence']?.toDouble(),
          rootTotalW: data['root_total_w']?.toDouble(),
        );
      } else {
        throw Exception('HF Space server error: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
