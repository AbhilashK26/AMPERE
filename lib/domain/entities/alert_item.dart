enum AlertType { anomaly, optimization, spike }

class AlertItem {
  final String id;
  final AlertType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final String actionLabel;

  const AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.actionLabel,
  });
}
