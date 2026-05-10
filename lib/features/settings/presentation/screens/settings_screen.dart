import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          // Data Sources section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 6),
            child: Text(
              'DATA SOURCES',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF71717A),
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: SwitchListTile(
              title: const Text(
                'Demo Mode Simulator',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: const Text(
                'Use virtual simulator instead of hardware node',
                style: TextStyle(color: Color(0xFF71717A), fontSize: 12),
              ),
              value: true,
              activeColor: const Color(0xFF10B77F),
              onChanged: (val) {},
            ),
          ),

          // Queue Management section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 6),
            child: Text(
              'QUEUE MANAGEMENT',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF71717A),
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: ListTile(
              title: const Text(
                'Force Sync Pending',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              trailing: const Icon(Icons.sync, color: Color(0xFF71717A)),
              onTap: () {},
            ),
          ),

          // About section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 6),
            child: Text(
              'ABOUT',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF71717A),
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: const ListTile(
              title: Text(
                'AMPERE v1.0.0',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: Text(
                'Physics-informed realtime energy monitor',
                style: TextStyle(color: Color(0xFF71717A), fontSize: 12),
              ),
              trailing: Icon(Icons.info_outline, color: Color(0xFF71717A)),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
