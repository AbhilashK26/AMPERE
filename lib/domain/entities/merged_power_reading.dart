import 'raw_power_reading.dart';
import 'reconstructed_power_reading.dart';

/// A fully-resolved reading: raw NodeMCU sample merged with the HF-space
/// reconstruction result. This is the canonical unit stored in Turso.
class MergedPowerReading {
  final RawPowerReading raw;
  final ReconstructedPowerReading reconstructed;

  const MergedPowerReading({
    required this.raw,
    required this.reconstructed,
  });

  // ── Convenience accessors ──────────────────────────────────────────────────
  String get deviceId => raw.deviceId;
  DateTime get timestamp => raw.timestamp;
  int get branchId => raw.branchId;
  double get rawPowerW => raw.rawPowerW;
  double get reconstructedPowerW => reconstructed.reconstructedPowerW;
  double get energyWh => reconstructed.energyWh;
  double? get rootTotalW => raw.rootTotalW;
  String? get insights => reconstructed.insights;
  double? get confidence => reconstructed.confidence;
  int? get sequenceId => raw.sequenceId;
}
