import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../domain/entities/demo_status.dart';
import '../../../demo/presentation/providers/demo_state_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demo = ref.watch(demoStateProvider);
    final isDemoMode = demo.isDemo;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(color: Color(0xFF27272A), height: 0.5),
        ),
      ),
      body: ListView(
        children: [
          // ── Data Sources ─────────────────────────────────────────────────
          const _SectionHeader(label: 'DATA SOURCES'),
          _Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(
                    'Demo Mode Simulator',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  subtitle: Text(
                    isDemoMode
                        ? 'Connected to 3D demo simulator'
                        : 'Use real hardware node',
                    style: const TextStyle(
                        color: Color(0xFF71717A), fontSize: 12),
                  ),
                  value: isDemoMode,
                  activeColor: const Color(0xFF10B77F),
                  onChanged: (val) {
                    if (val) {
                      ref
                          .read(demoStateProvider.notifier)
                          .startDemoStream(AppConstants.demoWsUrl);
                    } else {
                      ref
                          .read(demoStateProvider.notifier)
                          .stopDemoStream();
                    }
                  },
                ),
                if (isDemoMode) ...[
                  const Divider(color: Color(0xFF27272A), height: 1),
                  _DemoStatusRow(demo: demo),
                ],
              ],
            ),
          ),

          // ── Queue Management ─────────────────────────────────────────────
          const _SectionHeader(label: 'QUEUE MANAGEMENT'),
          _Card(
            child: ListTile(
              title: const Text(
                'Force Sync Pending',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              trailing: const Icon(Icons.sync, color: Color(0xFF71717A)),
              onTap: () {},
            ),
          ),

          // ── About ────────────────────────────────────────────────────────
          const _SectionHeader(label: 'ABOUT'),
          _Card(
            child: Column(
              children: [
                const ListTile(
                  title: Text(
                    'AMPERE v1.0.0',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Physics-informed realtime energy monitor',
                    style:
                        TextStyle(color: Color(0xFF71717A), fontSize: 12),
                  ),
                  trailing:
                      Icon(Icons.info_outline, color: Color(0xFF71717A)),
                ),
                const Divider(color: Color(0xFF27272A), height: 1),
                ListTile(
                  title: const Text(
                    'Source Mode',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  trailing: Text(
                    demo.sourceLabel,
                    style: const TextStyle(
                      color: Color(0xFF71717A),
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Demo status inline row ────────────────────────────────────────────────────

class _DemoStatusRow extends StatelessWidget {
  final DemoState demo;
  const _DemoStatusRow({required this.demo});

  @override
  Widget build(BuildContext context) {
    final rows = <_InfoEntry>[
      _InfoEntry('WS URL', AppConstants.demoWsUrl),
      _InfoEntry('Connected', demo.isConnected ? 'Yes' : 'No'),
      if (demo.simSpeed > 0)
        _InfoEntry('Sim Speed', '${demo.simSpeed}×'),
      if (demo.isPaused) _InfoEntry('Status', 'Paused'),
      if (demo.lastSequenceId != null)
        _InfoEntry('Last Seq', '${demo.lastSequenceId}'),
      if (demo.gapCount > 0)
        _InfoEntry('Gaps', '${demo.gapCount}'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows
            .map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(
                        e.label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF71717A),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        e.value,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _InfoEntry {
  final String label;
  final String value;
  const _InfoEntry(this.label, this.value);
}

// ── Shared layout widgets ─────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF71717A),
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: child,
    );
  }
}
