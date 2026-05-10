import 'package:isar/isar.dart';
import '../models/isar_raw_reading.dart';
import '../../../../domain/entities/raw_power_reading.dart';

class LocalPowerQueueDatasource {
  final Isar isar;

  LocalPowerQueueDatasource({required this.isar});

  Future<void> saveToPendingQueue(RawPowerReading reading) async {
    final isarReading = IsarRawReading()
      ..deviceId = reading.deviceId
      ..timestamp = reading.timestamp
      ..branchId = reading.branchId
      ..rawPowerW = reading.rawPowerW
      ..rootTotalW = reading.rootTotalW
      ..dwellSeconds = reading.dwellSeconds
      ..sequenceId = reading.sequenceId
      ..syncStatus = SyncStatus.pending
      ..retryCount = 0;

    await isar.writeTxn(() async {
      await isar.isarRawReadings.put(isarReading);
    });
  }

  Future<List<IsarRawReading>> getPendingReadings() async {
    return await isar.isarRawReadings
        .filter()
        .syncStatusEqualTo(SyncStatus.pending)
        .or()
        .syncStatusEqualTo(SyncStatus.failedRetryable)
        .findAll();
  }

  Future<void> updateStatus(
    Id id, 
    SyncStatus status, 
    {int? retryCount, DateTime? lastRetry}
  ) async {
    await isar.writeTxn(() async {
      final item = await isar.isarRawReadings.get(id);
      if (item != null) {
        item.syncStatus = status;
        if (retryCount != null) item.retryCount = retryCount;
        if (lastRetry != null) item.lastRetry = lastRetry;
        await isar.isarRawReadings.put(item);
      }
    });
  }

  Future<void> deleteFromQueue(Id id) async {
    await isar.writeTxn(() async {
      await isar.isarRawReadings.delete(id);
    });
  }

  Stream<List<IsarRawReading>> watchQueue() {
    return isar.isarRawReadings.where().watch(fireImmediately: true);
  }
}
