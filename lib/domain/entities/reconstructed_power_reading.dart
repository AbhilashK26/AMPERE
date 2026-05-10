class ReconstructedPowerReading {
  final String deviceId;
  final DateTime timestamp;
  final int branchId;
  final double rawPowerW;
  final double reconstructedPowerW;
  final double energyWh;
  final double? rootTotalW;
  final String? insights;
  final double? confidence;
  final int? sequenceId;

  const ReconstructedPowerReading({
    required this.deviceId,
    required this.timestamp,
    required this.branchId,
    required this.rawPowerW,
    required this.reconstructedPowerW,
    required this.energyWh,
    this.rootTotalW,
    this.insights,
    this.confidence,
    this.sequenceId,
  });
}
