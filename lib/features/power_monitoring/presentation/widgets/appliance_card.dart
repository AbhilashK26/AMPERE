import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../domain/entities/appliance.dart';

class ApplianceCard extends StatelessWidget {
  final Appliance appliance;
  final VoidCallback? onTap;

  const ApplianceCard({super.key, required this.appliance, this.onTap});

  Color get _accentColor {
    switch (appliance.status) {
      case ApplianceStatus.online:
        return const Color(0xFF10B77F);
      case ApplianceStatus.warning:
        return const Color(0xFFF59E0B);
      case ApplianceStatus.offline:
        return const Color(0xFF71717A);
    }
  }

  IconData get _icon {
    switch (appliance.iconName) {
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'iron':
        return Icons.iron;
      case 'tv':
        return Icons.tv;
      case 'lightbulb':
        return Icons.lightbulb_outline;
      case 'ac_unit':
        return Icons.ac_unit;
      case 'kitchen':
        return Icons.kitchen;
      case 'water_heater':
        return Icons.water_damage_outlined;
      case 'electric_car':
        return Icons.electric_car;
      default:
        return Icons.electrical_services;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = appliance.status == ApplianceStatus.offline;

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isOffline ? 0.55 : 1.0,
        child: Container(
          width: 148,
          height: 170,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF18181B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: appliance.status == ApplianceStatus.online
                  ? const Color(0xFF10B77F).withOpacity(0.35)
                  : const Color(0xFF27272A),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon + status dot row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF27272A),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(_icon, size: 18, color: Colors.white),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Name
              Text(
                appliance.name,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Power value
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: (appliance.currentPowerW / 1000)
                          .toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _accentColor,
                        fontFamily: 'monospace',
                      ),
                    ),
                    TextSpan(
                      text: ' kW',
                      style: TextStyle(
                        fontSize: 11,
                        color: _accentColor.withOpacity(0.7),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Sparkline
              SizedBox(
                height: 32,
                child: _Sparkline(
                  data: appliance.sparkline,
                  color: _accentColor,
                  isFlat: appliance.status == ApplianceStatus.warning ||
                      appliance.status == ApplianceStatus.offline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;
  final bool isFlat;

  const _Sparkline({
    required this.data,
    required this.color,
    required this.isFlat,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final spots = data.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    final maxY =
        data.reduce((a, b) => a > b ? a : b).clamp(0.1, double.infinity);

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: maxY * 1.3,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: !isFlat,
            color: color,
            barWidth: 1.5,
            dotData: const FlDotData(show: false),
            dashArray: isFlat ? [4, 4] : null,
            belowBarData: BarAreaData(
              show: !isFlat,
              color: color.withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }
}
