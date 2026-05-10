import '../../domain/entities/raw_power_reading.dart';

// ── Sampling pattern ─────────────────────────────────────────────────────────
// NodeMCU cycles through branches every 20 ms in round-robin order.
// Each branch is sampled every 4 × 20 ms = 80 ms (3-delta gap).
// The HF backend reconstructs the 3 missing values between each sparse sample.
//
// Branch mapping — home-01:
//   1 = Living Room (LED TV + standby devices)
//   2 = Kitchen     (refrigerator)
//   3 = AC / HVAC unit
//   4 = Water Heater
//
// Branch mapping — appliance-level (CSV-derived, second sampling window):
//   5 = Washing Machine
//   6 = Electric Iron
//   7 = LED TV (separate circuit)
//   8 = CFL Lamp bank
//
// CSV source: merged_training_data.csv (time vs appliance power readings).
// Scaling applied so values match real-world watt draws:
//   WM   → abs(csv) × 25   (0 – 2340 W heavy wash cycle)
//   Iron → abs(csv) × 22   (0 – 2001 W full-power iron)
//   TV   → abs(csv) × 9 + 5  (min 5 W idle)
//   CFL  → abs(csv) × 7 + 3  (min 3 W standby)
final List<RawPowerReading> mockRawReadings = [
  // ── Cycle 1  (t = 0 – 60 ms) ─────────────────────────────────────────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.000Z'),
    branchId: 1,
    rawPowerW: 312.5,
    rootTotalW: 6512.4,
    dwellSeconds: 0.02,
    sequenceId: 1,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.020Z'),
    branchId: 2,
    rawPowerW: 1823.4,
    rootTotalW: 6519.8,
    dwellSeconds: 0.02,
    sequenceId: 2,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.040Z'),
    branchId: 3,
    rawPowerW: 1654.8,
    rootTotalW: 6508.3,
    dwellSeconds: 0.02,
    sequenceId: 3,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.060Z'),
    branchId: 4,
    rawPowerW: 2847.3,
    rootTotalW: 6527.1,
    dwellSeconds: 0.02,
    sequenceId: 4,
  ),

  // ── Cycle 2  (t = 80 – 140 ms) ───────────────────────────────────────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.080Z'),
    branchId: 1,
    rawPowerW: 315.2,
    rootTotalW: 6534.5,
    dwellSeconds: 0.02,
    sequenceId: 5,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.100Z'),
    branchId: 2,
    rawPowerW: 1831.6,
    rootTotalW: 6528.1,
    dwellSeconds: 0.02,
    sequenceId: 6,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.120Z'),
    branchId: 3,
    rawPowerW: 1661.3,
    rootTotalW: 6541.7,
    dwellSeconds: 0.02,
    sequenceId: 7,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.140Z'),
    branchId: 4,
    rawPowerW: 2853.7,
    rootTotalW: 6546.2,
    dwellSeconds: 0.02,
    sequenceId: 8,
  ),

  // ── Cycle 3  (t = 160 – 220 ms) — water heater thermostat trips at 220 ms ─
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.160Z'),
    branchId: 1,
    rawPowerW: 318.9,
    rootTotalW: 6549.8,
    dwellSeconds: 0.02,
    sequenceId: 9,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.180Z'),
    branchId: 2,
    rawPowerW: 1840.2,
    rootTotalW: 6543.4,
    dwellSeconds: 0.02,
    sequenceId: 10,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.200Z'),
    branchId: 3,
    rawPowerW: 1668.5,
    rootTotalW: 6557.1,
    dwellSeconds: 0.02,
    sequenceId: 11,
  ),
  // Water heater element cuts off — thermostat satisfied
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.220Z'),
    branchId: 4,
    rawPowerW: 0.0,
    rootTotalW: 3701.6,
    dwellSeconds: 0.02,
    sequenceId: 12,
  ),

  // ── Cycle 4  (t = 240 – 300 ms) — fridge compressor also stops at 260 ms ─
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.240Z'),
    branchId: 1,
    rawPowerW: 321.4,
    rootTotalW: 2407.3,
    dwellSeconds: 0.02,
    sequenceId: 13,
  ),
  // Refrigerator compressor cycle ends — drops to idle draw
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.260Z'),
    branchId: 2,
    rawPowerW: 432.7,
    rootTotalW: 2398.6,
    dwellSeconds: 0.02,
    sequenceId: 14,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.280Z'),
    branchId: 3,
    rawPowerW: 1672.8,
    rootTotalW: 2412.9,
    dwellSeconds: 0.02,
    sequenceId: 15,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.300Z'),
    branchId: 4,
    rawPowerW: 0.0,
    rootTotalW: 2419.5,
    dwellSeconds: 0.02,
    sequenceId: 16,
  ),

  // ── Cycle 5  (t = 320 – 380 ms) ──────────────────────────────────────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.320Z'),
    branchId: 1,
    rawPowerW: 324.7,
    rootTotalW: 2423.8,
    dwellSeconds: 0.02,
    sequenceId: 17,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.340Z'),
    branchId: 2,
    rawPowerW: 427.3,
    rootTotalW: 2416.4,
    dwellSeconds: 0.02,
    sequenceId: 18,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.360Z'),
    branchId: 3,
    rawPowerW: 1679.2,
    rootTotalW: 2431.2,
    dwellSeconds: 0.02,
    sequenceId: 19,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T08:00:00.380Z'),
    branchId: 4,
    rawPowerW: 0.0,
    rootTotalW: 2428.7,
    dwellSeconds: 0.02,
    sequenceId: 20,
  ),

  // ── CSV-derived readings — 09:00 window ──────────────────────────────────
  // Source rows: CSV t=0.09 (cycle 1), t=0.61 (cycle 2),
  //              t=0.97 (cycle 3 – peak), t=1.53 (cycle 4), t=2.25 (cycle 5)

  // ── Cycle 1  (CSV row t=0.09 — moderate load) ────────────────────────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.000Z'),
    branchId: 5,
    rawPowerW: 894.5,
    rootTotalW: 2739.0,
    dwellSeconds: 0.02,
    sequenceId: 21,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.020Z'),
    branchId: 6,
    rawPowerW: 1319.8,
    rootTotalW: 2739.0,
    dwellSeconds: 0.02,
    sequenceId: 22,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.040Z'),
    branchId: 7,
    rawPowerW: 11.5,
    rootTotalW: 2739.0,
    dwellSeconds: 0.02,
    sequenceId: 23,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.060Z'),
    branchId: 8,
    rawPowerW: 13.2,
    rootTotalW: 2739.0,
    dwellSeconds: 0.02,
    sequenceId: 24,
  ),

  // ── Cycle 2  (CSV row t=0.61 — iron cooling, wash slowing) ───────────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.080Z'),
    branchId: 5,
    rawPowerW: 625.0,
    rootTotalW: 1311.0,
    dwellSeconds: 0.02,
    sequenceId: 25,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.100Z'),
    branchId: 6,
    rawPowerW: 150.0,
    rootTotalW: 1311.0,
    dwellSeconds: 0.02,
    sequenceId: 26,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.120Z'),
    branchId: 7,
    rawPowerW: 25.9,
    rootTotalW: 1311.0,
    dwellSeconds: 0.02,
    sequenceId: 27,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.140Z'),
    branchId: 8,
    rawPowerW: 10.1,
    rootTotalW: 1311.0,
    dwellSeconds: 0.02,
    sequenceId: 28,
  ),

  // ── Cycle 3  (CSV row t=0.97 — peak load: heavy wash + iron at full power) ─
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.160Z'),
    branchId: 5,
    rawPowerW: 2336.5,
    rootTotalW: 4995.5,
    dwellSeconds: 0.02,
    sequenceId: 29,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.180Z'),
    branchId: 6,
    rawPowerW: 2000.9,
    rootTotalW: 4995.5,
    dwellSeconds: 0.02,
    sequenceId: 30,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.200Z'),
    branchId: 7,
    rawPowerW: 128.4,
    rootTotalW: 4995.5,
    dwellSeconds: 0.02,
    sequenceId: 31,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.220Z'),
    branchId: 8,
    rawPowerW: 29.7,
    rootTotalW: 4995.5,
    dwellSeconds: 0.02,
    sequenceId: 32,
  ),

  // ── Cycle 4  (CSV row t=1.53 — mid-cycle, iron at partial power) ─────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.240Z'),
    branchId: 5,
    rawPowerW: 435.0,
    rootTotalW: 1598.3,
    dwellSeconds: 0.02,
    sequenceId: 33,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.260Z'),
    branchId: 6,
    rawPowerW: 620.6,
    rootTotalW: 1598.3,
    dwellSeconds: 0.02,
    sequenceId: 34,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.280Z'),
    branchId: 7,
    rawPowerW: 34.7,
    rootTotalW: 1598.3,
    dwellSeconds: 0.02,
    sequenceId: 35,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.300Z'),
    branchId: 8,
    rawPowerW: 8.0,
    rootTotalW: 1598.3,
    dwellSeconds: 0.02,
    sequenceId: 36,
  ),

  // ── Cycle 5  (CSV row t=2.25 — winding down, low steady state) ───────────
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.320Z'),
    branchId: 5,
    rawPowerW: 405.3,
    rootTotalW: 1307.0,
    dwellSeconds: 0.02,
    sequenceId: 37,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.340Z'),
    branchId: 6,
    rawPowerW: 381.3,
    rootTotalW: 1307.0,
    dwellSeconds: 0.02,
    sequenceId: 38,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.360Z'),
    branchId: 7,
    rawPowerW: 12.8,
    rootTotalW: 1307.0,
    dwellSeconds: 0.02,
    sequenceId: 39,
  ),
  RawPowerReading(
    deviceId: 'home-01',
    timestamp: DateTime.parse('2026-05-10T09:00:00.380Z'),
    branchId: 8,
    rawPowerW: 7.6,
    rootTotalW: 1307.0,
    dwellSeconds: 0.02,
    sequenceId: 40,
  ),
];