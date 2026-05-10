import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/entities/alert_item.dart';

class AlertsState {
  final List<AlertItem> todayAlerts;
  final List<AlertItem> weekAlerts;

  const AlertsState({
    required this.todayAlerts,
    required this.weekAlerts,
  });

  int get total => todayAlerts.length + weekAlerts.length;

  AlertsState copyWith({
    List<AlertItem>? todayAlerts,
    List<AlertItem>? weekAlerts,
  }) =>
      AlertsState(
        todayAlerts: todayAlerts ?? this.todayAlerts,
        weekAlerts: weekAlerts ?? this.weekAlerts,
      );
}

class AlertsNotifier extends StateNotifier<AlertsState> {
  AlertsNotifier()
      : super(AlertsState(
          todayAlerts: [
            AlertItem(
              id: '1',
              type: AlertType.anomaly,
              title: 'HVAC Anomaly',
              description:
                  'Compressor cycling inefficiently — 12% above baseline',
              timestamp: DateTime(2026, 5, 11, 10, 24),
              actionLabel: 'View',
            ),
            AlertItem(
              id: '2',
              type: AlertType.optimization,
              title: 'Optimization Ready',
              description:
                  'Shift washing machine to off-peak hours and save ~\$0.40/day',
              timestamp: DateTime(2026, 5, 11, 8, 15),
              actionLabel: 'Apply',
            ),
          ],
          weekAlerts: [
            AlertItem(
              id: '3',
              type: AlertType.spike,
              title: 'Baseline Spike',
              description:
                  'Unusual draw detected on circuit 4 (Water Heater)',
              timestamp: DateTime(2026, 5, 5, 16, 30),
              actionLabel: 'View',
            ),
            AlertItem(
              id: '4',
              type: AlertType.optimization,
              title: 'Fridge Efficiency',
              description:
                  'Refrigerator door seal inefficiency detected — costing ~\$0.18/day',
              timestamp: DateTime(2026, 5, 7, 9, 45),
              actionLabel: 'Apply',
            ),
          ],
        ));

  void dismiss(String id) {
    state = state.copyWith(
      todayAlerts: state.todayAlerts.where((a) => a.id != id).toList(),
      weekAlerts: state.weekAlerts.where((a) => a.id != id).toList(),
    );
  }

  void clearAll() {
    state = state.copyWith(todayAlerts: [], weekAlerts: []);
  }
}

final alertsProvider =
    StateNotifierProvider<AlertsNotifier, AlertsState>((ref) {
  return AlertsNotifier();
});
