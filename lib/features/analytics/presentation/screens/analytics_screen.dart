import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedPeriod = 2; // default: 24 h
  static const _periods = ['1 h', '6 h', '24 h', '7 d'];

  // ── Power over time (kW) per period ──────────────────────────────────────
  static const _chartData = <int, List<List<double>>>{
    0: [
      // 1 h — 6 points (every 10 min)
      [0, 1.2], [1, 1.5], [2, 1.3], [3, 1.8], [4, 1.6], [5, 2.0],
    ],
    1: [
      // 6 h — 7 points (every ~50 min)
      [0, 0.9], [1, 1.8], [2, 2.5], [3, 1.6], [4, 3.0], [5, 2.1], [6, 1.4],
    ],
    2: [
      // 24 h — 12 points (every 2 h)
      [0, 0.8], [1, 1.4], [2, 2.1], [3, 3.5], [4, 2.8], [5, 4.2],
      [6, 5.8], [7, 4.5], [8, 3.2], [9, 2.4], [10, 1.9], [11, 2.2],
    ],
    3: [
      // 7 d — 7 points (one per day)
      [0, 1.2], [1, 2.5], [2, 1.9], [3, 3.8], [4, 2.1], [5, 4.6], [6, 3.2],
    ],
  };

  // ── Summary metrics per period ────────────────────────────────────────────
  // [totalKWh, avgKW, peakKW, estCostUSD]
  static const _metrics = <int, List<double>>{
    0: [1.4, 1.4, 2.0, 0.17],
    1: [11.3, 1.9, 3.0, 1.36],
    2: [34.2, 1.4, 5.8, 4.12],
    3: [198.6, 1.2, 4.6, 23.83],
  };

  // ── Per-appliance energy share (kWh) for each period ─────────────────────
  static const _applianceEnergy = <int, List<double>>{
    // [WM, Iron, LED TV, CFL, HVAC, Fridge, Water Heater]
    0: [0.18, 0.26, 0.02, 0.01, 0.62, 0.12, 0.0],
    1: [1.1, 1.6, 0.1, 0.05, 4.8, 0.8, 0.0],
    2: [3.4, 4.9, 0.3, 0.15, 14.2, 2.4, 0.0],
    3: [18.6, 26.4, 1.8, 0.9, 88.0, 14.2, 0.0],
  };

  static const _applianceNames = [
    'Wash',
    'Iron',
    'TV',
    'CFL',
    'HVAC',
    'Fridge',
    'W.Heater',
  ];

  static const _applianceColors = [
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF10B77F),
    Color(0xFFA855F7),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
    Color(0xFF71717A),
  ];

  List<FlSpot> get _spots => (_chartData[_selectedPeriod] ?? [])
      .map((p) => FlSpot(p[0], p[1]))
      .toList();

  double get _maxY {
    final spots = _spots;
    if (spots.isEmpty) return 6.0;
    final m = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    return (m * 1.25).ceilToDouble().clamp(2.0, double.infinity);
  }

  List<double> get _currentMetrics =>
      _metrics[_selectedPeriod] ?? [0, 0, 0, 0];

  List<double> get _currentAppEnergy =>
      _applianceEnergy[_selectedPeriod] ?? List.filled(7, 0.0);

  @override
  Widget build(BuildContext context) {
    final spots = _spots;
    final maxY = _maxY;
    final interval = (maxY / 3).clamp(0.5, 4.0);
    final metrics = _currentMetrics;
    final appEnergy = _currentAppEnergy;
    final maxBar =
        appEnergy.reduce((a, b) => a > b ? a : b).clamp(0.01, double.infinity);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Analytics',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Time-period filter ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF18181B),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF27272A)),
                ),
                child: Row(
                  children: List.generate(_periods.length, (i) {
                    final active = _selectedPeriod == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFF10B77F)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _periods[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: active
                                  ? Colors.white
                                  : const Color(0xFF71717A),
                              fontWeight: active
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Total power line chart ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF18181B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF27272A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 10),
                      child: Text(
                        'Total Power Draw',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: interval,
                            getDrawingHorizontalLine: (_) => const FlLine(
                              color: Color(0xFF27272A),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 36,
                                interval: interval,
                                getTitlesWidget: (v, _) => Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text(
                                    '${v.toStringAsFixed(1)} kW',
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: Color(0xFF71717A),
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minY: 0,
                          maxY: maxY,
                          lineBarsData: [
                            // Previous period (dashed, 72% of current)
                            LineChartBarData(
                              spots: spots
                                  .map((s) => FlSpot(s.x, s.y * 0.72))
                                  .toList(),
                              isCurved: true,
                              color:
                                  const Color(0xFF71717A).withOpacity(0.45),
                              barWidth: 1.5,
                              dotData: const FlDotData(show: false),
                              dashArray: [6, 4],
                              belowBarData: BarAreaData(show: false),
                            ),
                            // Current period
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: const Color(0xFF10B77F),
                              barWidth: 2.5,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x4D10B77F),
                                    Color(0x0010B77F),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 6, bottom: 2),
                      child: Center(
                        child: Text(
                          'HOLD FOR DETAILS  •  PINCH TO ZOOM',
                          style: TextStyle(
                            fontSize: 9,
                            color: Color(0xFF71717A),
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Summary metrics 2×2 ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.65,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _MetricCard(
                    label: 'TOTAL CONSUMED',
                    value: _formatKwh(metrics[0]),
                    unit: 'kWh',
                    accentColor: const Color(0xFF10B77F),
                  ),
                  _MetricCard(
                    label: 'AVG LOAD',
                    value: metrics[1].toStringAsFixed(1),
                    unit: 'kW',
                  ),
                  _MetricCard(
                    label: 'PEAK DRAW',
                    value: metrics[2].toStringAsFixed(1),
                    unit: 'kW',
                    dotColor: const Color(0xFFF59E0B),
                  ),
                  _MetricCard(
                    label: 'EST COST',
                    value: '\$${metrics[3].toStringAsFixed(2)}',
                    unit: '',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Per-appliance energy breakdown (horizontal bar chart) ─────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF18181B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF27272A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Appliance Breakdown',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...List.generate(_applianceNames.length, (i) {
                      final kWh = appEnergy[i];
                      final frac = kWh / maxBar;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 62,
                              child: Text(
                                _applianceNames[i],
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF71717A),
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: frac.clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: const Color(0xFF27272A),
                                  valueColor: AlwaysStoppedAnimation(
                                      _applianceColors[i]),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 48,
                              child: Text(
                                _formatKwh(kWh),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Hourly heat-map strip (power intensity) ───────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF18181B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF27272A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Usage Intensity (24 h)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF10B77F).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'kWh / HOUR',
                            style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF10B77F),
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _HourlyHeatMap(),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('12 AM',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF71717A))),
                        Text('6 AM',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF71717A))),
                        Text('12 PM',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF71717A))),
                        Text('6 PM',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF71717A))),
                        Text('11 PM',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF71717A))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _formatKwh(double v) {
    if (v >= 100) return v.toStringAsFixed(0);
    if (v >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }
}

// ── Hourly heat-map strip ─────────────────────────────────────────────────────

class _HourlyHeatMap extends StatelessWidget {
  // 24 hourly kWh intensities (mock realistic home usage pattern)
  static const _hourly = [
    0.3, 0.2, 0.2, 0.2, 0.3, 0.5,  // 12–5 AM
    1.2, 2.1, 2.8, 1.8, 1.4, 1.6,  // 6–11 AM
    3.2, 2.4, 1.8, 1.6, 2.0, 3.8,  // 12–5 PM
    4.5, 5.2, 4.8, 3.1, 1.8, 0.8,  // 6–11 PM
  ];

  @override
  Widget build(BuildContext context) {
    const max = 5.2;
    return Row(
      children: List.generate(24, (h) {
        final intensity = (_hourly[h] / max).clamp(0.0, 1.0);
        return Expanded(
          child: Tooltip(
            message: '${_label(h)}: ${_hourly[h].toStringAsFixed(1)} kWh',
            child: Container(
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: Color.lerp(
                  const Color(0xFF27272A),
                  const Color(0xFF10B77F),
                  intensity,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  String _label(int h) {
    if (h == 0) return '12 AM';
    if (h < 12) return '$h AM';
    if (h == 12) return '12 PM';
    return '${h - 12} PM';
  }
}

// ── Metric card ───────────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color? accentColor;
  final Color? dotColor;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    this.accentColor,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF71717A),
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (dotColor != null)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: accentColor ?? Colors.white,
                  fontFamily: 'monospace',
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF71717A),
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
