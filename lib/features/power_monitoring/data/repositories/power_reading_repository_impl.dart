import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../../domain/repositories/power_reading_repository.dart';
import '../../../../domain/entities/raw_power_reading.dart';
import '../datasources/local_power_queue_datasource.dart';
import '../datasources/hf_reconstruction_api.dart';
import '../datasources/turso_power_datasource.dart';
import '../models/isar_raw_reading.dart';

class PowerReadingRepositoryImpl implements PowerReadingRepository {
  final LocalPowerQueueDatasource localQueue;
  final HfReconstructionApi hfApi;
  final TursoPowerDatasource tursoDb;

  PowerReadingRepositoryImpl({
    required this.localQueue,
    required this.hfApi,
    required this.tursoDb,
  });

  @override
  Future<void> queueRawReading(RawPowerReading reading) async {
    debugPrint('Reading received and queued locally.');
    await localQueue.saveToPendingQueue(reading);
    
    // Optionally trigger an immediate sync without awaiting
    syncPendingReadings().ignore();
  }

  @override
  Future<void> syncPendingReadings() async {
    final pendingItems = await localQueue.getPendingReadings();
    
    for (final item in pendingItems) {
      // Exponential backoff check
      if (item.syncStatus == SyncStatus.failedRetryable && item.lastRetry != null) {
        // Base delay seconds: 2^retryCount (max 60 seconds as per PDF)
        final delaySeconds = min(60, pow(2, item.retryCount)).toInt();
        final nextAcceptableAttempt = item.lastRetry!.add(Duration(seconds: delaySeconds));
        
        if (DateTime.now().isBefore(nextAcceptableAttempt)) {
          // Skip this item until backoff period passes
          continue; 
        }
      }

      await localQueue.updateStatus(item.id, SyncStatus.processing);
      
      try {
        debugPrint('Reconstruction request started for branch \${item.branchId}');
        
        // Convert Isar item to Entity
        final rawReading = RawPowerReading(
          deviceId: item.deviceId,
          timestamp: item.timestamp,
          branchId: item.branchId,
          rawPowerW: item.rawPowerW,
          dwellSeconds: item.dwellSeconds,
          rootTotalW: item.rootTotalW,
          sequenceId: item.sequenceId,
        );

        // Reach out to HF Space Backend
        final reconstructed = await hfApi.reconstruct(rawReading);
        debugPrint('Reconstruction request succeeded.');

        // Save successfully processed reading to Turso Database
        await tursoDb.saveRawAndReconstructed(
          rawReading: rawReading, 
          reconstructedReading: reconstructed
        );
        debugPrint('Turso write succeeded.');

        // Successfully handled across the board - remove it from pending queue
        await localQueue.deleteFromQueue(item.id);
        
      } catch (e) {
        debugPrint('Reconstruction/Turso request failed: \$e');
        
        // Handle failure by bumping retry count
        final newRetryCount = item.retryCount + 1;
        // Move to permanent failure if retries exceed threshold (e.g. 5)
        final newStatus = newRetryCount >= 5 
            ? SyncStatus.failedPermanent 
            : SyncStatus.failedRetryable;
            
        await localQueue.updateStatus(
          item.id, 
          newStatus, 
          retryCount: newRetryCount, 
          lastRetry: DateTime.now()
        );
        
        debugPrint('Retry scheduled (attempt \$newRetryCount)');
      }
    }
  }

  @override
  Stream<List<RawPowerReading>> watchLocalReadings() {
    return localQueue.watchQueue().map((isarList) {
      return isarList.map((isarObj) => RawPowerReading(
        deviceId: isarObj.deviceId,
        timestamp: isarObj.timestamp,
        branchId: isarObj.branchId,
        rawPowerW: isarObj.rawPowerW,
        rootTotalW: isarObj.rootTotalW,
        dwellSeconds: isarObj.dwellSeconds,
        sequenceId: isarObj.sequenceId,
      )).toList();
    });
  }
}
