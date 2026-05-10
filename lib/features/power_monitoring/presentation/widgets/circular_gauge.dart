import 'dart:math' as math;
import 'package:flutter/material.dart';

class CircularGauge extends StatefulWidget {
  final double currentDrawW;
  final double baseLoadW;
  final double maxDrawW;

  const CircularGauge({
    super.key,
    required this.currentDrawW,
    required this.baseLoadW,
    this.maxDrawW = 8000.0,
  });

  @override
  State<CircularGauge> createState() => _CircularGaugeState();
}

class _CircularGaugeState extends State<CircularGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentKW = widget.currentDrawW / 1000;
    final baseKW = widget.baseLoadW / 1000;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        return SizedBox(
          width: 240,
          height: 240,
          child: CustomPaint(
            painter: _GaugePainter(
              currentFraction:
                  (widget.currentDrawW / widget.maxDrawW).clamp(0.0, 1.0),
              baseFraction:
                  (widget.baseLoadW / widget.maxDrawW).clamp(0.0, 1.0),
              pulseOpacity: _pulseAnimation.value,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'CURRENT DRAW',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF71717A),
                      letterSpacing: 1.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: currentKW.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const TextSpan(
                          text: ' kW',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF10B77F),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFF59E0B),
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Base: ${baseKW.toStringAsFixed(1)} kW',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF59E0B),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double currentFraction;
  final double baseFraction;
  final double pulseOpacity;

  // 270° arc starting at -135° (bottom-left to bottom-right)
  static const double _startAngle = -math.pi * 0.75;
  static const double _sweepTotal = math.pi * 1.5;

  const _GaugePainter({
    required this.currentFraction,
    required this.baseFraction,
    required this.pulseOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2 - 10;
    final midR = size.width / 2 - 26;
    final innerR = size.width / 2 - 42;

    // --- Dashed track ring (outermost) ---
    _drawDashedArc(
      canvas,
      center,
      outerR,
      _startAngle,
      _sweepTotal,
      Paint()
        ..color = const Color(0xFF27272A)
        ..strokeWidth = 7
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // --- Active load arc (middle ring, primary green with glow) ---
    final activeSweep = _sweepTotal * currentFraction;
    // Glow layer
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: midR),
      _startAngle,
      activeSweep,
      false,
      Paint()
        ..color = const Color(0xFF10B77F).withOpacity(0.35 * pulseOpacity)
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Solid layer
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: midR),
      _startAngle,
      activeSweep,
      false,
      Paint()
        ..color = const Color(0xFF10B77F)
        ..strokeWidth = 7
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // --- Base load arc (inner ring, amber) ---
    final baseSweep = _sweepTotal * baseFraction;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      _startAngle,
      baseSweep,
      false,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawDashedArc(Canvas canvas, Offset center, double radius,
      double startAngle, double sweepAngle, Paint paint) {
    const dashCount = 40;
    const dashFraction = 0.55;
    final step = sweepAngle / dashCount;
    final dashSweep = step * dashFraction;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + i * step,
        dashSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.currentFraction != currentFraction ||
      old.baseFraction != baseFraction ||
      old.pulseOpacity != pulseOpacity;
}
