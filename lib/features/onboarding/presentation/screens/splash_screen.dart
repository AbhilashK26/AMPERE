import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _glowController;
  late final AnimationController _nodeController;
  late final Animation<double> _glowAnimation;
  late final Animation<double> _nodeAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _nodeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.35, end: 0.75).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _nodeAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _nodeController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    _nodeController.dispose();
    super.dispose();
  }

  void _proceed() => context.go('/');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      body: SafeArea(
        child: Stack(
          children: [
            // Skip button
            Positioned(
              top: 12,
              right: 20,
              child: TextButton(
                onPressed: _proceed,
                child: const Text(
                  'SKIP',
                  style: TextStyle(
                    color: Color(0xFF71717A),
                    letterSpacing: 1.5,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            Column(
              children: [
                // Kinetic animation area
                Expanded(
                  child: AnimatedBuilder(
                    animation:
                        Listenable.merge([_glowAnimation, _nodeAnimation]),
                    builder: (context, _) => CustomPaint(
                      painter: _KineticPainter(
                        glowOpacity: _glowAnimation.value,
                        nodeScale: _nodeAnimation.value,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),

                // Bottom content panel
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF18181B),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(
                      top: BorderSide(color: Color(0xFF27272A)),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Absolute Precision.',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Physics-informed AI reconstructs sparse grid data into real-time, dense insights.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF71717A),
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Progress dots
                      Row(
                        children: [
                          _ProgressDot(filled: true),
                          const SizedBox(width: 6),
                          _ProgressDot(filled: false),
                          const SizedBox(width: 6),
                          _ProgressDot(filled: false),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // INITIALIZE button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: _proceed,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                                color: Color(0xFF10B77F), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'INITIALIZE',
                            style: TextStyle(
                              letterSpacing: 2.5,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  final bool filled;
  const _ProgressDot({required this.filled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: filled ? 24 : 16,
      height: 4,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF10B77F) : const Color(0xFF27272A),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _KineticPainter extends CustomPainter {
  final double glowOpacity;
  final double nodeScale;

  const _KineticPainter({
    required this.glowOpacity,
    required this.nodeScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Radial green glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.fromRGBO(16, 183, 127, glowOpacity * 0.4),
          const Color(0x0010B77F),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.5));
    canvas.drawCircle(center, size.width * 0.5, glowPaint);

    // Dashed horizontal line (left side)
    _drawDashedLine(
      canvas,
      Offset(0, center.dy),
      Offset(center.dx - 10, center.dy),
      Paint()
        ..color = const Color(0xFF27272A)
        ..strokeWidth = 1.0,
    );

    // Solid line (right side, green tinted)
    canvas.drawLine(
      Offset(center.dx + 10, center.dy),
      Offset(size.width, center.dy),
      Paint()
        ..color = const Color(0xFF10B77F).withOpacity(0.7)
        ..strokeWidth = 1.0,
    );

    // Glowing node
    canvas.drawCircle(
      center,
      6.0 * nodeScale,
      Paint()
        ..color = const Color(0xFF10B77F).withOpacity(0.3 * nodeScale)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * nodeScale),
    );
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = const Color(0xFF10B77F),
    );
  }

  void _drawDashedLine(
      Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    double x = start.dx;
    while (x < end.dx) {
      final dashEnd = (x + dashWidth).clamp(start.dx, end.dx);
      canvas.drawLine(Offset(x, start.dy), Offset(dashEnd, start.dy), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_KineticPainter old) =>
      old.glowOpacity != glowOpacity || old.nodeScale != nodeScale;
}
