import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:summora/core/constants/app_colors.dart';

// ---------------- Topographic background ----------------

class TopoPainter extends CustomPainter {
  final Color color;
  final double opacity;
  final double seed;
  const TopoPainter({this.color = AppColors.pine, this.opacity = 0.055, this.seed = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = color.withValues(alpha: opacity);
    final rnd = math.Random(seed.hashCode);
    for (int ring = 0; ring < 9; ring++) {
      final cx = size.width * (0.15 + rnd.nextDouble() * 0.75);
      final cy = size.height * (0.1 + rnd.nextDouble() * 0.8);
      final rBase = 26.0 + ring * 26.0;
      final path = Path();
      for (int i = 0; i <= 40; i++) {
        final a = i / 40 * math.pi * 2;
        final wobble = math.sin(a * 3 + ring * 1.7 + seed) * 8 + math.sin(a * 5 + ring) * 4;
        final r = rBase + wobble;
        final x = cx + math.cos(a) * r * 1.35;
        final y = cy + math.sin(a) * r;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(TopoPainter old) => old.seed != seed || old.opacity != opacity;
}

class TopoBackground extends StatelessWidget {
  final Widget child;
  final double seed;
  const TopoBackground({super.key, required this.child, this.seed = 0});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: TopoPainter(seed: seed))),
        child,
      ],
    );
  }
}

