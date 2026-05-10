import '../entities/raw_power_reading.dart';

abstract class PowerReadingRepository {
  /// Receives a raw reading and pushes it to the local Isar queue
  Future<void> queueRawReading(RawPowerReading reading);

  /// Triggers a sync of all pending requests to the HF Space backend
  /// Implements exponential backoff strategy natively
  Future<void> syncPendingReadings();

  /// Gets the realtime stream of reconstructed readings suitable for UI charts (fl_chart)
  Stream<List<RawPowerReading>> watchLocalReadings();
}
