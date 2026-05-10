import 'package:isar/isar.dart';

part 'isar_raw_reading.g.dart';

@collection
class IsarRawReading {
  Id id = Isar.autoIncrement;
  
  @Index(type: IndexType.value)
  late String deviceId;
  
  @Index(type: IndexType.value)
  late DateTime timestamp;
  
  late int branchId;
  late double rawPowerW;
  double? rootTotalW;
  late double dwellSeconds;
  int? sequenceId;

  @Enumerated(EnumType.name)
  SyncStatus syncStatus = SyncStatus.pending;
  
  int retryCount = 0;
  DateTime? lastRetry;
}

enum SyncStatus {
  pending,
  processing,
  synced,
  failedRetryable,
  failedPermanent
}
