import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/mock/mock_merged_readings.dart';
import '../../../../domain/entities/appliance.dart';
import '../../../../domain/entities/reconstructed_power_reading.dart';
import 'dashboard_state.dart';

class PowerDashboardController
    extends StateNotifier<AsyncValue<DashboardState>> {
  PowerDashboardController() : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() async {
    await Future.delayed(const Duration(seconds: 1));

    final recentReadings =
        mockMergedReadings.map((m) => m.reconstructed).toList();

    // Pick the insight from the highest-draw reading — most actionable signal
    final peakReading = mockMergedReadings
        .reduce((a, b) => a.rawPowerW > b.rawPowerW ? a : b);
    final latestInsight = peakReading.insights;

    state = AsyncValue.data(DashboardState(
      currentDrawW: 5120.0,
      baseLoadW: 850.0,
      dailyCostUSD: 5.84,
      gridStatus: 'Grid Stable',
      alertCount: 2,
      appliances: const [
        // ── CSV-derived appliances ──────────────────────────────────────────
        Appliance(
          id: 'washing_machine',
          name: 'Washing Machine',
          iconName: 'local_laundry_service',
          currentPowerW: 894.5,
          status: ApplianceStatus.online,
          sparkline: [0.6, 0.9, 1.3, 0.9, 2.3, 0.6, 1.4, 0.9],
        ),
        Appliance(
          id: 'electric_iron',
          name: 'Electric Iron',
          iconName: 'iron',
          currentPowerW: 1319.8,
          status: ApplianceStatus.online,
          sparkline: [1.3, 0.2, 1.3, 0.2, 2.0, 0.7, 1.3, 0.2],
        ),
        Appliance(
          id: 'led_tv',
          name: 'LED TV',
          iconName: 'tv',
          currentPowerW: 85.0,
          status: ApplianceStatus.online,
          sparkline: [0.08, 0.09, 0.11, 0.13, 0.12, 0.09, 0.08, 0.09],
        ),
        Appliance(
          id: 'cfl_lamp',
          name: 'CFL Lamp Bank',
          iconName: 'lightbulb',
          currentPowerW: 22.0,
          status: ApplianceStatus.online,
          sparkline: [0.02, 0.02, 0.03, 0.03, 0.03, 0.02, 0.02, 0.02],
        ),
        // ── Hardware-level appliances (branches 1-4) ────────────────────────
        Appliance(
          id: 'hvac',
          name: 'AC / HVAC',
          iconName: 'ac_unit',
          currentPowerW: 1672.8,
          status: ApplianceStatus.online,
          sparkline: [1.6, 1.7, 1.7, 1.7, 1.7, 1.7, 1.7, 1.7],
        ),
        Appliance(
          id: 'fridge',
          name: 'Refrigerator',
          iconName: 'kitchen',
          currentPowerW: 432.7,
          status: ApplianceStatus.warning,
          sparkline: [0.8, 0.8, 0.8, 0.8, 0.9, 0.8, 0.8, 0.4],
        ),
        Appliance(
          id: 'water_heater',
          name: 'Water Heater',
          iconName: 'water_heater',
          currentPowerW: 0.0,
          status: ApplianceStatus.offline,
          sparkline: [2.8, 2.9, 2.9, 0.0, 0.0, 0.0, 0.0, 0.0],
        ),
      ],
      recentReadings: recentReadings,
      rawReadings: const [],
      latestInsight: latestInsight,
    ));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    _init();
  }
}

final powerDashboardControllerProvider =
    StateNotifierProvider<PowerDashboardController, AsyncValue<DashboardState>>(
        (ref) {
  return PowerDashboardController();
});
