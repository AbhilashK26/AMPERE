import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../../domain/entities/ampere_measurement.dart';
import '../../../../domain/entities/demo_status.dart';

// ── Message types ─────────────────────────────────────────────────────────────

sealed class DemoMessage {}

class MeasurementMessage extends DemoMessage {
  final AmpereMeasurement measurement;
  MeasurementMessage(this.measurement);
}

class StatusMessage extends DemoMessage {
  final DemoStatus status;
  StatusMessage(this.status);
}

class ResetMessage extends DemoMessage {
  final int? newSequenceId;
  ResetMessage({this.newSequenceId});
}

class ConnectedMessage extends DemoMessage {}

class DisconnectedMessage extends DemoMessage {}

// ── Service ───────────────────────────────────────────────────────────────────

/// Manages a WebSocket connection to the 3D demo simulator relay.
/// Parses every incoming message and emits typed [DemoMessage] events.
/// Reconnects automatically on disconnect (3-second backoff).
class DemoStreamService {
  WebSocket? _ws;
  StreamController<DemoMessage>? _controller;
  bool _disposed = false;
  String? _currentUrl;

  Stream<DemoMessage> connect(String url) {
    _currentUrl = url;
    _controller?.close();
    _controller = StreamController<DemoMessage>.broadcast();
    _doConnect(url);
    return _controller!.stream;
  }

  void _doConnect(String url) async {
    if (_disposed) return;
    try {
      _ws = await WebSocket.connect(url);
      _controller?.add(ConnectedMessage());
      debugPrint('DemoStream: connected → $url');

      _ws!.listen(
        _onMessage,
        onError: (e) {
          debugPrint('DemoStream: error — $e');
          _scheduleReconnect(url);
        },
        onDone: () {
          debugPrint('DemoStream: disconnected');
          _controller?.add(DisconnectedMessage());
          _scheduleReconnect(url);
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('DemoStream: connect failed ($e) — retrying in 3s');
      _controller?.add(DisconnectedMessage());
      _scheduleReconnect(url);
    }
  }

  void _onMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = json['type'] as String?;

      if (type == 'demo_status') {
        _controller?.add(StatusMessage(DemoStatus.fromJson(json)));
      } else if (type == 'demo_reset') {
        final newSeq = (json['new_sequence_id'] as num?)?.toInt();
        _controller?.add(ResetMessage(newSequenceId: newSeq));
      } else {
        // No 'type' field → assume measurement payload
        final m = AmpereMeasurement.tryFromJson(json);
        if (m != null) {
          _controller?.add(MeasurementMessage(m));
        } else {
          debugPrint('DemoStream: invalid measurement payload — $json');
        }
      }
    } catch (e) {
      debugPrint('DemoStream: parse error — $e');
    }
  }

  void _scheduleReconnect(String url) async {
    if (_disposed || _controller == null || _controller!.isClosed) return;
    await Future.delayed(const Duration(seconds: 3));
    if (!_disposed && _currentUrl == url) _doConnect(url);
  }

  void disconnect() {
    _currentUrl = null;
    _ws?.close();
    _ws = null;
  }

  void dispose() {
    _disposed = true;
    disconnect();
    _controller?.close();
    _controller = null;
  }
}
