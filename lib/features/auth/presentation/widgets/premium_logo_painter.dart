import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class PremiumLogoWidget extends StatelessWidget {
  final double size;
  const PremiumLogoWidget({super.key, this.size = 180});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Ambient glow behind the logo
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5E72E4).withOpacity(0.15),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
          ),
          // Custom Painted logo with glassmorphism reflections
          CustomPaint(
            size: Size(size, size),
            painter: PremiumLogoPainter(),
          ),
        ],
      ),
    );
  }
}

class PremiumLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // We will draw two overlapping thick chevrons (angled bands)
    // Chevron 1 (Foreground, Top-Right)
    // Chevron 2 (Background, Bottom-Left)

    final double strokeWidth = w * 0.09; // Sleek, modern thick stroke

    // Define points for Chevron 1 (Foreground)
    final p1Start = Offset(w * 0.55, h * 0.22);
    final p1Corner = Offset(w * 0.78, h * 0.45);
    final p1End = Offset(w * 0.95, h * 0.28);

    // Define points for Chevron 2 (Background)
    final p2Start = Offset(w * 0.32, h * 0.42);
    final p2Corner = Offset(w * 0.55, h * 0.65);
    final p2End = Offset(w * 0.72, h * 0.48);

    // Draw Shadows first for authentic overlay feel
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black.withOpacity(0.4)
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8);

    final path1 = Path()
      ..moveTo(p1Start.dx, p1Start.dy)
      ..lineTo(p1Corner.dx, p1Corner.dy)
      ..lineTo(p1End.dx, p1End.dy);

    final path2 = Path()
      ..moveTo(p2Start.dx, p2Start.dy)
      ..lineTo(p2Corner.dx, p2Corner.dy)
      ..lineTo(p2End.dx, p2End.dy);

    // Draw shadows
    canvas.drawPath(path2, shadowPaint);
    canvas.drawPath(path1, shadowPaint);

    // Metallic Gradient for Background Chevron (Chevron 2)
    final bgGradient = ui.Gradient.linear(
      p2Start,
      p2Corner,
      [
        const ui.Color(0xFF3B4A66).withOpacity(0.6),
        const ui.Color(0xFF1E2638).withOpacity(0.8),
      ],
    );

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = bgGradient;

    canvas.drawPath(path2, bgPaint);

    // Glass/Metallic Glowing Gradient for Foreground Chevron (Chevron 1)
    final fgGradient = ui.Gradient.linear(
      p1Start,
      p1Corner,
      [
        const ui.Color(0xFFE2E8F0), // Highly reflective silver
        const ui.Color(0xFF94A3B8), // Sleek metallic gray
        const ui.Color(0xFF475569), // Dark steel
      ],
      [0.0, 0.5, 1.0],
    );

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = fgGradient;

    canvas.drawPath(path1, fgPaint);

    // Glass Edge Specular Highlights (thin white line along the top/left edge)
    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 // Sleek thin reflection edge
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withOpacity(0.8);

    // Overlay thin highlight path
    final highlightPath1 = Path()
      ..moveTo(p1Start.dx - 1, p1Start.dy - 1)
      ..lineTo(p1Corner.dx - 1, p1Corner.dy - 1)
      ..lineTo(p1End.dx - 1, p1End.dy - 1);

    canvas.drawPath(highlightPath1, highlightPaint);
    
    final highlightPath2 = Path()
      ..moveTo(p2Start.dx - 1, p2Start.dy - 1)
      ..lineTo(p2Corner.dx - 1, p2Corner.dy - 1)
      ..lineTo(p2End.dx - 1, p2End.dy - 1);
      
    canvas.drawPath(highlightPath2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withOpacity(0.4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
