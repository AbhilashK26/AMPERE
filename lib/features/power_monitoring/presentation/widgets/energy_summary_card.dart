import 'package:flutter/material.dart';

class EnergySummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const EnergySummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF71717A), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, fontFamily: 'JetBrains Mono')),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B77F),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF10B77F), fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            ],
          )
        ],
      ),
    );
  }
}
