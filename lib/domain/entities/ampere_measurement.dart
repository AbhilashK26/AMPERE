/// A single measurement payload — identical format whether the source is
/// real NodeMCU hardware, the 3D demo simulator, or a replay file.
class AmpereMeasurement {
  final String deviceId;
  final DateTime timestamp;
  final int branchId;
  final double rawPowerW;
  final double rootTotalW;
  final double dwellSeconds;
  final int sequenceId;

  const AmpereMeasurement({
    required this.deviceId,
    required this.timestamp,
    required this.branchId,
    required this.rawPowerW,
    required this.rootTotalW,
    required this.dwellSeconds,
    required this.sequenceId,
  });

  factory AmpereMeasurement.fromJson(Map<String, dynamic> json) {
    return AmpereMeasurement(
      deviceId: json['device_id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      branchId: (json['branch_id'] as num).toInt(),
      rawPowerW: (json['raw_power_w'] as num).toDouble(),
      rootTotalW: (json['root_total_w'] as num).toDouble(),
      dwellSeconds: (json['dwell_seconds'] as num).toDouble(),
      sequenceId: (json['sequence_id'] as num).toInt(),
    );
  }

  /// Returns null instead of throwing on malformed payloads.
  static AmpereMeasurement? tryFromJson(Map<String, dynamic> json) {
    try {
      return AmpereMeasurement.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
