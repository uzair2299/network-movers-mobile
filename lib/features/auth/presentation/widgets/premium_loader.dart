import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:network_mover/app/app_theme.dart';

class PremiumLoaderOverlay extends StatefulWidget {
  final String message;
  const PremiumLoaderOverlay({
    super.key,
    this.message = 'SECURE CONNECTING',
  });

  @override
  State<PremiumLoaderOverlay> createState() => _PremiumLoaderOverlayState();
}

class _PremiumLoaderOverlayState extends State<PremiumLoaderOverlay>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Rotation animation for spinner
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Pulse animation for text
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: const Color(0xFF0A0E1A).withOpacity(0.55),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: AppTheme.darkInputBg.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppTheme.darkInputBorder.withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Spinning glowing rings
                    RotationTransition(
                      turns: _rotationController,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: CustomPaint(
                          painter: GlowingSpinnerPainter(),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Pulsing/Breathing Message
                    FadeTransition(
                      opacity: _pulseAnimation,
                      child: Text(
                        widget.message.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.5,
                          shadows: [
                            Shadow(
                              color: AppTheme.premiumIndigo,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlowingSpinnerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = math.min(w, h) / 2;

    // Ring 1 (Outer Indigo Arc)
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final outerGradient = ui.Gradient.sweep(
      center,
      [
        AppTheme.premiumIndigo.withOpacity(0.0),
        AppTheme.premiumIndigo,
      ],
      [0.0, 1.0],
    );
    outerPaint.shader = outerGradient;
    
    // Draw outer arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 4),
      -math.pi / 2,
      math.pi * 1.5,
      false,
      outerPaint,
    );

    // Ring 2 (Inner Cyan Arc - Rotates counter direction)
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final innerGradient = ui.Gradient.sweep(
      center,
      [
        const Color(0xFF00ADEF).withOpacity(0.0),
        const Color(0xFF00ADEF),
      ],
      [0.0, 1.0],
    );
    innerPaint.shader = innerGradient;

    // Draw inner arc, offset and smaller
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 16),
      math.pi,
      math.pi * 1.25,
      false,
      innerPaint,
    );

    // Glowing dot cap on Ring 1
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2);
      
    // Point at 270 degrees (top center of the sweep)
    canvas.drawCircle(Offset(center.dx, center.dy - radius + 4), 3.5, dotPaint);
    canvas.drawCircle(Offset(center.dx, center.dy - radius + 4), 1.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
