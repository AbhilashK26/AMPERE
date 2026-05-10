import '../../../../domain/entities/reconstructed_power_reading.dart';
import '../../../../domain/entities/raw_power_reading.dart';
import '../../../../domain/entities/appliance.dart';

class DashboardState {
  final double currentDrawW;
  final double baseLoadW;
  final double dailyCostUSD;
  final String gridStatus;
  final int alertCount;
  final List<Appliance> appliances;
  final List<ReconstructedPowerReading> recentReadings;
  final List<RawPowerReading> rawReadings;
  final String? latestInsight;

  DashboardState({
    required this.currentDrawW,
    required this.baseLoadW,
    required this.dailyCostUSD,
    required this.gridStatus,
    required this.alertCount,
    required this.appliances,
    required this.recentReadings,
    required this.rawReadings,
    this.latestInsight,
  });
}
