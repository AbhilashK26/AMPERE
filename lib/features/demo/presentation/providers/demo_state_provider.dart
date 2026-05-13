import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/ampere_measurement.dart';
import '../../../../domain/entities/demo_status.dart';
import '../../data/services/demo_stream_service.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class DemoState {
  final AmpereSourceMode sourceMode;
  final DemoStatus? demoStatus;
  final bool isConnected;
  final AmpereMeasurement? latestMeasurement;
  final int gapCount;
  final int invalidCount;
  final int? lastSequenceId;
  final String? wsUrl;

  const DemoState({
    this.sourceMode = AmpereSourceMode.unknown,
    this.demoStatus,
    this.isConnected = false,
    this.latestMeasurement,
    this.gapCount = 0,
    this.invalidCount = 0,
    this.lastSequenceId,
    this.wsUrl,
  });

  bool get isDemo => sourceMode == AmpereSourceMode.demoSimulator;
  bool get isPaused => demoStatus?.isPaused ?? false;
  int get simSpeed => demoStatus?.simSpeed ?? 1;
  String get sourceLabel => switch (sourceMode) {
        AmpereSourceMode.demoSimulator => '3D Demo Simulator',
        AmpereSourceMode.realHardware => 'Real Hardware',
        AmpereSourceMode.replay => 'Replay',
        AmpereSourceMode.unknown => 'Unknown',
      };

  DemoState copyWith({
    AmpereSourceMode? sourceMode,
    DemoStatus? demoStatus,
    bool clearDemoStatus = false,
    bool? isConnected,
    AmpereMeasurement? latestMeasurement,
    int? gapCount,
    int? invalidCount,
    int? lastSequenceId,
    bool clearLastSeq = false,
    String? wsUrl,
  }) =>
      DemoState(
        sourceMode: sourceMode ?? this.sourceMode,
        demoStatus:
            clearDemoStatus ? null : (demoStatus ?? this.demoStatus),
        isConnected: isConnected ?? this.isConnected,
        latestMeasurement:
            latestMeasurement ?? this.latestMeasurement,
        gapCount: gapCount ?? this.gapCount,
        invalidCount: invalidCount ?? this.invalidCount,
        lastSequenceId:
            clearLastSeq ? null : (lastSequenceId ?? this.lastSequenceId),
        wsUrl: wsUrl ?? this.wsUrl,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class DemoStateNotifier extends StateNotifier<DemoState> {
  final _service = DemoStreamService();
  StreamSubscription<DemoMessage>? _sub;

  DemoStateNotifier() : super(const DemoState());

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Connect to the 3D simulator WebSocket relay.
  void startDemoStream(String wsUrl) {
    _sub?.cancel();
    state = state.copyWith(
      sourceMode: AmpereSourceMode.demoSimulator,
      wsUrl: wsUrl,
    );
    _sub = _service.connect(wsUrl).listen(_onMessage);
  }

  /// Disconnect and revert to real-hardware mode.
  void stopDemoStream() {
    _sub?.cancel();
    _sub = null;
    _service.disconnect();
    state = const DemoState(sourceMode: AmpereSourceMode.realHardware);
  }

  /// Manually set the source mode (e.g. from Settings toggle).
  void setSourceMode(AmpereSourceMode mode) {
    if (mode != AmpereSourceMode.demoSimulator) {
      stopDemoStream();
    } else {
      state = state.copyWith(sourceMode: mode);
    }
  }

  // ── Internal message handler ───────────────────────────────────────────────

  void _onMessage(DemoMessage msg) {
    switch (msg) {
      case ConnectedMessage():
        state = state.copyWith(isConnected: true);

      case DisconnectedMessage():
        state = state.copyWith(isConnected: false);

      case MeasurementMessage(:final measurement):
        final lastSeq = state.lastSequenceId;
        final hasGap =
            lastSeq != null && measurement.sequenceId > lastSeq + 1;

        // Auto-detect demo source from device_id prefix
        final autoDemo = measurement.deviceId.startsWith('demo-');

        state = state.copyWith(
          sourceMode: autoDemo
              ? AmpereSourceMode.demoSimulator
              : state.sourceMode,
          latestMeasurement: measurement,
          gapCount: hasGap ? state.gapCount + 1 : state.gapCount,
          lastSequenceId: measurement.sequenceId,
        );

      case StatusMessage(:final status):
        state = state.copyWith(
          demoStatus: status,
          sourceMode: status.isDemo
              ? AmpereSourceMode.demoSimulator
              : AmpereSourceMode.realHardware,
        );

      case ResetMessage(:final newSequenceId):
        state = state.copyWith(
          clearDemoStatus: true,
          clearLastSeq: true,
          lastSequenceId: newSequenceId,
          gapCount: 0,
          invalidCount: 0,
        );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _service.dispose();
    super.dispose();
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final demoStateProvider =
    StateNotifierProvider<DemoStateNotifier, DemoState>(
  (ref) => DemoStateNotifier(),
);
