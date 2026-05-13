import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/entities/demo_status.dart';
import '../providers/demo_state_provider.dart';

/// Shown at the top of the dashboard only when demo/simulator mode is active.
/// Completely hidden (zero height) in real-hardware mode.
class DemoBanner extends ConsumerWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoStateProvider);
    if (!demo.isDemo) return const SizedBox.shrink();

    final speed = demo.simSpeed;
    final isPaused = demo.isPaused;
    final deviceId = demo.demoStatus?.deviceId ??
        demo.latestMeasurement?.deviceId ??
        'demo';
    final isConnected = demo.isConnected;

    // Accent colour scales with simulation speed
    final accentColor = isPaused || !isConnected
        ? const Color(0xFF71717A)
        : speed >= 100
            ? const Color(0xFFEF4444)
            : speed >= 50
                ? const Color(0xFFF59E0B)
                : speed >= 10
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF10B77F);

    final badgeText = !isConnected
        ? 'CONNECTING'
        : isPaused
            ? 'PAUSED'
            : '${speed}×';

    final subtitleText = !isConnected
        ? 'Connecting to simulator...'
        : isPaused
            ? 'Simulation paused'
            : speed > 1
                ? 'Accelerated simulated dwell samples'
                : 'Real-time simulated samples';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.07),
        border: Border(
          bottom: BorderSide(
              color: accentColor.withOpacity(0.25), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Icon(
            !isConnected
                ? Icons.wifi_off_outlined
                : isPaused
                    ? Icons.pause_circle_outline
                    : Icons.science_outlined,
            size: 13,
            color: accentColor,
          ),
          const SizedBox(width: 7),

          // DEMO MODE label
          Text(
            'DEMO MODE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: accentColor,
              letterSpacing: 1.2,
              fontFamily: 'monospace',
            ),
          ),

          // Dot separator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text('·',
                style: TextStyle(
                    color: accentColor.withOpacity(0.6), fontSize: 10)),
          ),

          // Speed / status badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: accentColor,
                fontFamily: 'monospace',
                letterSpacing: 0.5,
              ),
            ),
          ),

          const SizedBox(width: 7),

          // Subtitle (fills remaining space)
          Expanded(
            child: Text(
              subtitleText,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                color: accentColor.withOpacity(0.65),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

          // Device ID chip
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF27272A),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              deviceId,
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF71717A),
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small source label chip for the dashboard header.
/// Shows "3D Demo Simulator" or "Real Hardware".
class SourceLabel extends ConsumerWidget {
  const SourceLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoStateProvider);
    final String label;
    final Color color;
    if (demo.sourceMode == AmpereSourceMode.demoSimulator) {
      label = '3D DEMO';
      color = const Color(0xFF3B82F6);
    } else if (demo.sourceMode == AmpereSourceMode.realHardware) {
      label = 'HARDWARE';
      color = const Color(0xFF10B77F);
    } else {
      label = 'UNKNOWN';
      color = const Color(0xFF71717A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
