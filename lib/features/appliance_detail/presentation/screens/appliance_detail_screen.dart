import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/mock/mock_merged_readings.dart';
import '../../../../domain/entities/appliance.dart';
import '../../../../domain/entities/merged_power_reading.dart';
import '../../../power_monitoring/presentation/controllers/power_dashboard_controller.dart';

// Maps appliance ID → the branch ID used in mock readings
const _kBranchById = {
  'fridge': 2,
  'hvac': 3,
  'water_heater': 4,
  'washing_machine': 5,
  'electric_iron': 6,
  'led_tv': 7,
  'cfl_lamp': 8,
};

class ApplianceDetailScreen extends ConsumerStatefulWidget {
  final String applianceId;

  const ApplianceDetailScreen({super.key, required this.applianceId});

  @override
  ConsumerState<ApplianceDetailScreen> createState() =>
      _ApplianceDetailScreenState();
}

class _ApplianceDetailScreenState
    extends ConsumerState<ApplianceDetailScreen> {
  bool _isDense = true;

  String _fmtTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  List<_EventData> _buildEvents(List<_BranchReading> readings) {
    return readings.reversed.take(3).map((r) {
      final IconData icon;
      final Color color;
      if (r.rawPowerW <= 0) {
        icon = Icons.power_off_outlined;
        color = const Color(0xFF71717A);
      } else if (r.rawPowerW > 2000) {
        icon = Icons.warning_amber_rounded;
        color = const Color(0xFFF59E0B);
      } else {
        icon = Icons.bolt_outlined;
        color = const Color(0xFF10B77F);
      }
      return _EventData(
        icon: icon,
        iconColor: color,
        label: r.insight,
        time: _fmtTime(r.timestamp),
        dimmed: r.rawPowerW <= 0,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(powerDashboardControllerProvider);

    return dashState.when(
      loading: () => const Scaffold(
        backgroundColor: Color(0xFF0A0A0C),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF10B77F)),
        ),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0C),
        body: Center(
          child: Text('Error: $e', style: const TextStyle(color: Colors.red)),
        ),
      ),
      data: (state) {
        // ── Look up appliance ─────────────────────────────────────────────
        final appliance = state.appliances.firstWhere(
          (a) => a.id == widget.applianceId,
          orElse: () => state.appliances.first,
        );

        // ── Get branch readings from mock merged data ─────────────────────
        final branchId = _kBranchById[widget.applianceId];
        final filtered = branchId != null
            ? mockMergedReadings
                .where((m) => m.branchId == branchId)
                .toList()
            : <MergedPowerReading>[];
        final branchReadings = filtered
            .map((m) => _BranchReading(
                  rawPowerW: m.rawPowerW,
                  reconstructedPowerW: m.reconstructedPowerW,
                  insight: m.insights ?? 'Monitoring active',
                  confidence: m.confidence ?? 0.0,
                  timestamp: m.timestamp,
                ))
            .toList();

        // ── Latest insight + confidence ───────────────────────────────────
        final latestReading = branchReadings.isNotEmpty
            ? branchReadings.lastWhere(
                (r) => r.insight.isNotEmpty,
                orElse: () => branchReadings.last,
              )
            : null;
        final insight = latestReading?.insight ?? 'No data available';
        final confidence = latestReading?.confidence ?? 0.0;

        // ── Chart data ────────────────────────────────────────────────────
        final denseSpots = branchReadings.isEmpty
            ? _kFallbackDense
            : branchReadings
                .asMap()
                .entries
                .map((e) => FlSpot(
                    e.key.toDouble(), e.value.reconstructedPowerW / 1000))
                .toList();

        final rawSpots = branchReadings.isEmpty
            ? _kFallbackRaw
            : branchReadings
                .asMap()
                .entries
                .map((e) =>
                    FlSpot(e.key.toDouble(), e.value.rawPowerW / 1000))
                .toList();

        final maxY = denseSpots
                .map((s) => s.y)
                .fold(0.0, (a, b) => a > b ? a : b) *
            1.3;
        final chartMaxY = maxY < 0.1 ? 0.5 : maxY;
        final yInterval = chartMaxY <= 0.5
            ? 0.1
            : chartMaxY <= 1.5
                ? 0.5
                : 1.0;

        // ── X-axis labels ─────────────────────────────────────────────────
        final xLabels = branchReadings.length >= 3
            ? [
                _fmtTime(branchReadings.first.timestamp),
                _fmtTime(branchReadings[branchReadings.length ~/ 2].timestamp),
                _fmtTime(branchReadings.last.timestamp),
              ]
            : ['T+0ms', 'T+1ms', 'T+2ms'];

        // ── Status labels ─────────────────────────────────────────────────
        final (statusLabel, statusColor) = switch (appliance.status) {
          ApplianceStatus.online => ('ACTIVE', const Color(0xFF10B77F)),
          ApplianceStatus.warning => ('WARNING', const Color(0xFFF59E0B)),
          ApplianceStatus.offline => ('OFFLINE', const Color(0xFF71717A)),
        };

        final (badgeLabel, badgeColor) = switch (appliance.status) {
          ApplianceStatus.warning => ('ANOMALY', const Color(0xFFF59E0B)),
          ApplianceStatus.offline => ('OFFLINE', const Color(0xFF71717A)),
          ApplianceStatus.online => ('NOMINAL', const Color(0xFF10B77F)),
        };

        final drawKw = appliance.status == ApplianceStatus.offline
            ? '0.00 kW'
            : '${(appliance.currentPowerW / 1000).toStringAsFixed(2)} kW';

        final dailyCost =
            '\$${(appliance.currentPowerW / 1000 * 24 * 0.12).toStringAsFixed(2)}';

        final events = _buildEvents(branchReadings);

        // ── Scaffold ──────────────────────────────────────────────────────
        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0C),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // ── Sticky App Bar ───────────────────────────────────────
                SliverAppBar(
                  backgroundColor: const Color(0xFF0A0A0C),
                  surfaceTintColor: Colors.transparent,
                  pinned: true,
                  elevation: 0,
                  leading: IconButton(
                    icon:
                        const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        appliance.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              color: statusColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.more_vert,
                          color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(58),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0A0A0C),
                        border: Border(
                          top: BorderSide(
                              color: Color(0xFF27272A), width: 0.5),
                          bottom: BorderSide(
                              color: Color(0xFF27272A), width: 0.5),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'REAL-TIME DRAW',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF71717A),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                drawKw,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'DAILY COST',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF71717A),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                dailyCost,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Body content ─────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _AiInsightCard(
                        insight: insight,
                        badgeLabel: badgeLabel,
                        badgeColor: badgeColor,
                        confidence: confidence,
                      ),
                      const SizedBox(height: 20),
                      _TelemetryCard(
                        isDense: _isDense,
                        denseSpots: denseSpots,
                        rawSpots: rawSpots,
                        xLabels: xLabels,
                        maxY: chartMaxY,
                        yInterval: yInterval,
                        onToggle: (v) =>
                            setState(() => _isDense = v == 1),
                      ),
                      const SizedBox(height: 20),
                      _RecentEventsCard(events: events),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Internal data classes ─────────────────────────────────────────────────────

class _BranchReading {
  final double rawPowerW;
  final double reconstructedPowerW;
  final String insight;
  final double confidence;
  final DateTime timestamp;

  const _BranchReading({
    required this.rawPowerW,
    required this.reconstructedPowerW,
    required this.insight,
    required this.confidence,
    required this.timestamp,
  });
}

class _EventData {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String time;
  final bool dimmed;

  const _EventData({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.time,
    this.dimmed = false,
  });
}

// Fallback chart data when branch readings are unavailable
const _kFallbackDense = [
  FlSpot(0, 0.3), FlSpot(1, 0.9), FlSpot(2, 1.7), FlSpot(3, 2.4),
  FlSpot(4, 1.8), FlSpot(5, 0.8), FlSpot(6, 1.2), FlSpot(7, 2.1),
  FlSpot(8, 2.5), FlSpot(9, 1.4), FlSpot(10, 0.6), FlSpot(11, 2.6),
];
const _kFallbackRaw = [
  FlSpot(1, 0.8), FlSpot(3, 2.3), FlSpot(5, 0.7),
  FlSpot(7, 2.0), FlSpot(9, 1.3), FlSpot(11, 2.5),
];

// ── AI Insight card ───────────────────────────────────────────────────────────

class _AiInsightCard extends StatelessWidget {
  final String insight;
  final String badgeLabel;
  final Color badgeColor;
  final double confidence;

  const _AiInsightCard({
    required this.insight,
    required this.badgeLabel,
    required this.badgeColor,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: badgeColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.show_chart,
                    color: badgeColor, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Kinetic AI Insight',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 9,
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            insight,
            style: const TextStyle(
              color: Color(0xFFD1D5DB),
              fontSize: 13,
              height: 1.55,
            ),
          ),
          if (confidence > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'Confidence',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF71717A),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: confidence,
                      backgroundColor:
                          const Color(0xFF27272A),
                      color: badgeColor,
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(confidence * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.build_outlined, size: 16),
              label: const Text('Optimize Schedule'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27272A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Power Telemetry card ──────────────────────────────────────────────────────

class _TelemetryCard extends StatelessWidget {
  final bool isDense;
  final List<FlSpot> denseSpots;
  final List<FlSpot> rawSpots;
  final List<String> xLabels;
  final double maxY;
  final double yInterval;
  final ValueChanged<int> onToggle;

  const _TelemetryCard({
    required this.isDense,
    required this.denseSpots,
    required this.rawSpots,
    required this.xLabels,
    required this.maxY,
    required this.yInterval,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final spots = isDense ? denseSpots : rawSpots;
    final xMax =
        spots.isEmpty ? 11.0 : spots.map((s) => s.x).reduce((a, b) => a > b ? a : b);
    final xInterval = (xMax / (xLabels.length - 1)).clamp(1.0, xMax);

    return Container(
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
                'Power Telemetry',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              _TogglePill(
                options: const ['RAW', 'DENSE'],
                selectedIndex: isDense ? 1 : 0,
                onChanged: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: yInterval,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: Color(0x1AFFFFFF),
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: yInterval,
                      getTitlesWidget: (v, _) => Text(
                        v.toStringAsFixed(
                            yInterval < 0.5 ? 1 : 0),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF71717A),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: xInterval,
                      getTitlesWidget: (v, _) {
                        final idx =
                            (v / xInterval).round().clamp(0, xLabels.length - 1);
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            xLabels[idx],
                            style: const TextStyle(
                              fontSize: 8,
                              color: Color(0xFF71717A),
                              fontFamily: 'monospace',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minY: 0,
                maxY: maxY,
                lineBarsData: isDense
                    ? _denseLines(denseSpots)
                    : _rawLines(rawSpots),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              _LegendDot(
                  color: Color(0xFF10B77F),
                  label: 'AI RECONSTRUCTED'),
              SizedBox(width: 16),
              _LegendDot(
                  color: Color(0xFF71717A), label: 'RAW SENSORS'),
            ],
          ),
        ],
      ),
    );
  }

  List<LineChartBarData> _denseLines(List<FlSpot> spots) => [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF10B77F),
          barWidth: 2,
          dotData: FlDotData(
            show: true,
            checkToShowDot: (spot, _) =>
                spots.isNotEmpty && spot.x == spots.last.x,
            getDotPainter: (spot, percent, bar, index) =>
                FlDotCirclePainter(
              radius: 5,
              color: Colors.black,
              strokeWidth: 2,
              strokeColor: const Color(0xFF10B77F),
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x4010B77F), Color(0x0010B77F)],
            ),
          ),
        ),
      ];

  List<LineChartBarData> _rawLines(List<FlSpot> spots) => [
        LineChartBarData(
          spots: spots,
          isCurved: false,
          color: Colors.transparent,
          barWidth: 0,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, bar, index) =>
                FlDotCirclePainter(
              radius: 3,
              color: const Color(0xFF71717A),
              strokeWidth: 0,
              strokeColor: Colors.transparent,
            ),
          ),
        ),
      ];
}

// ── Recent Events card ────────────────────────────────────────────────────────

class _RecentEventsCard extends StatelessWidget {
  final List<_EventData> events;

  const _RecentEventsCard({required this.events});

  @override
  Widget build(BuildContext context) {
    final rows = events.isEmpty
        ? [
            _EventData(
              icon: Icons.check_circle_outline,
              iconColor: const Color(0xFF10B77F),
              label: 'No recent events',
              time: '--:--:--',
              dimmed: true,
            ),
          ]
        : events;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              'Recent Events',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const Divider(color: Color(0xFF27272A), height: 1),
          ...rows.expand((e) => [
                _EventRow(
                  icon: e.icon,
                  iconColor: e.iconColor,
                  label: e.label,
                  time: e.time,
                  dimmed: e.dimmed,
                ),
                if (e != rows.last)
                  const Divider(
                      color: Color(0xFF27272A),
                      height: 1,
                      indent: 16),
              ]),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String time;
  final bool dimmed;

  const _EventRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.time,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: dimmed
                    ? const Color(0xFF71717A)
                    : Colors.white,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF71717A),
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────

class _TogglePill extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _TogglePill({
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFF27272A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.asMap().entries.map((e) {
          final active = e.key == selectedIndex;
          return GestureDetector(
            onTap: () => onChanged(e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFF10B77F)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Text(
                e.value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? Colors.white
                      : const Color(0xFF71717A),
                ),
              ),
            ),
          );
        }).toList(),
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
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF71717A),
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
