enum ApplianceStatus { online, warning, offline }

class Appliance {
  final String id;
  final String name;
  final String iconName;
  final double currentPowerW;
  final ApplianceStatus status;
  final List<double> sparkline;

  const Appliance({
    required this.id,
    required this.name,
    required this.iconName,
    required this.currentPowerW,
    required this.status,
    required this.sparkline,
  });
}
