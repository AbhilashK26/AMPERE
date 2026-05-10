import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../domain/entities/reconstructed_power_reading.dart';

class LiveTelemetryChart extends StatelessWidget {
  final List<ReconstructedPowerReading> readings;

  const LiveTelemetryChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Live Telemetry',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'REAL-TIME RECONSTRUCTION',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8,
                  color: Color(0xFF71717A),
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _LegendDot(color: const Color(0xFF71717A), label: 'RAW'),
            const SizedBox(width: 12),
            _LegendDot(color: const Color(0xFF3B82F6), label: 'DENSE AI'),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 160,
          child: readings.isEmpty ? _mockChart() : _dataChart(),
        ),
      ],
    );
  }

  Widget _mockChart() {
    // Realistic mock: raw = sparse dots, dense = smooth curve
    const rawSpots = [
      FlSpot(0, 1.0),
      FlSpot(2, 2.8),
      FlSpot(5, 1.5),
      FlSpot(7, 3.8),
      FlSpot(10, 2.1),
      FlSpot(11, 4.8),
    ];
    const denseSpots = [
      FlSpot(0, 1.1),
      FlSpot(1, 1.9),
      FlSpot(2, 2.9),
      FlSpot(3, 2.1),
      FlSpot(4, 1.7),
      FlSpot(5, 1.6),
      FlSpot(6, 2.6),
      FlSpot(7, 3.9),
      FlSpot(8, 3.2),
      FlSpot(9, 2.5),
      FlSpot(10, 2.2),
      FlSpot(11, 4.9),
    ];
    return _buildChart(rawSpots, denseSpots, 5.5);
  }

  Widget _dataChart() {
    final maxRaw = readings.map((r) => r.rawPowerW).reduce((a, b) => a > b ? a : b);
    final maxDense = readings
        .map((r) => r.reconstructedPowerW)
        .reduce((a, b) => a > b ? a : b);
    final maxW = (maxRaw > maxDense ? maxRaw : maxDense) / 1000;

    final rawSpots = <FlSpot>[];
    final denseSpots = <FlSpot>[];
    for (int i = 0; i < readings.length; i++) {
      rawSpots.add(FlSpot(i.toDouble(), readings[i].rawPowerW / 1000));
      denseSpots
          .add(FlSpot(i.toDouble(), readings[i].reconstructedPowerW / 1000));
    }
    return _buildChart(rawSpots, denseSpots, maxW * 1.2);
  }

  Widget _buildChart(
      List<FlSpot> rawSpots, List<FlSpot> denseSpots, double maxY) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 2,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: Color(0xFF27272A),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: maxY / 2,
              getTitlesWidget: (value, _) => Text(
                '${value.toStringAsFixed(0)}k',
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF71717A),
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          // Raw: invisible line, only dots shown
          LineChartBarData(
            spots: rawSpots,
            isCurved: false,
            color: Colors.transparent,
            barWidth: 0,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) =>
                  FlDotCirclePainter(
                radius: 2.0,
                color: const Color(0xFF71717A),
                strokeWidth: 0,
                strokeColor: Colors.transparent,
              ),
            ),
          ),
          // Dense AI: smooth sapphire line with gradient fill
          LineChartBarData(
            spots: denseSpots,
            isCurved: true,
            color: const Color(0xFF3B82F6),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x4D3B82F6),
                  Color(0x003B82F6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFF71717A),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
