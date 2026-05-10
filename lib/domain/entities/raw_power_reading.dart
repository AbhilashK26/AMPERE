class RawPowerReading {
  final String deviceId;
  final DateTime timestamp;
  final int branchId;
  final double rawPowerW;
  final double? rootTotalW;
  final double dwellSeconds;
  final int? sequenceId;

  const RawPowerReading({
    required this.deviceId,
    required this.timestamp,
    required this.branchId,
    required this.rawPowerW,
    this.rootTotalW,
    required this.dwellSeconds,
    this.sequenceId,
  });
}
