enum AmpereSourceMode { realHardware, demoSimulator, replay, unknown }

/// Cosmetic-only status sent by the simulator/relay.
/// Flutter uses this only for UI indicators — never for core data logic.
class DemoStatus {
  final bool isDemo;
  final bool isPaused;
  final int simSpeed;
  final DateTime? simTime;
  final String? deviceId;

  const DemoStatus({
    required this.isDemo,
    required this.isPaused,
    required this.simSpeed,
    this.simTime,
    this.deviceId,
  });

  factory DemoStatus.fromJson(Map<String, dynamic> json) {
    return DemoStatus(
      isDemo: json['is_demo'] as bool? ?? false,
      isPaused: json['is_paused'] as bool? ?? false,
      simSpeed: (json['sim_speed'] as num?)?.toInt() ?? 1,
      simTime: json['sim_time'] != null
          ? DateTime.tryParse(json['sim_time'] as String)
          : null,
      deviceId: json['device_id'] as String?,
    );
  }
}
