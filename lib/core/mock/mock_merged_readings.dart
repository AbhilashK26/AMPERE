import '../../domain/entities/merged_power_reading.dart';
import 'mock_raw_readings.dart';
import 'mock_reconstructed_readings.dart';

/// Zips the raw and reconstructed mock lists into merged readings.
/// Index i in [mockMergedReadings] corresponds to the same event in both
/// source lists (same sequenceId, timestamp, and branchId).
final List<MergedPowerReading> mockMergedReadings = List.generate(
  mockRawReadings.length,
  (i) => MergedPowerReading(
    raw: mockRawReadings[i],
    reconstructed: mockReconstructedReadings[i],
  ),
);
