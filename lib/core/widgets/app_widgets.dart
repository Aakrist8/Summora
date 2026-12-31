import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';

// ---------------- Logo ----------------

class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 32});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.pine, shape: BoxShape.circle),
      child: Icon(Icons.landscape, color: Colors.white, size: size * 0.58),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  final String initials;
  final double size;
  final VoidCallback? onTap;
  const AvatarCircle({super.key, required this.initials, this.size = 38, this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.pineSoft,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.pine.withValues(alpha: 0.25)),
        ),
        alignment: Alignment.center,
        child: Text(initials,
            style: GoogleFonts.inter(fontSize: size * 0.36, fontWeight: FontWeight.w700, color: AppColors.pine)),
      ),
    );
  }
}

// ---------------- Photo ----------------

class NetworkPhoto extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  const NetworkPhoto({super.key, required this.url, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: 1200,
        errorBuilder: (context, error, stack) {
          return Container(
            width: width,
            height: height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.pine, Color(0xFF3E6B5B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Icon(Icons.landscape, color: Colors.white.withValues(alpha: 0.7), size: 44),
          );
        },
      );
    }
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: 1200,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.pine, Color(0xFF3E6B5B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
        );
      },
      errorBuilder: (context, error, stack) {
        return Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.pine, Color(0xFF3E6B5B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Icon(Icons.landscape, color: Colors.white.withValues(alpha: 0.7), size: 44),
        );
      },
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;
  const Pill({super.key, required this.text, required this.bg, required this.fg, this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
        Text(text, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
      ]),
    );
  }
}

class StatRing extends StatelessWidget {
  final double percent;
  final double size;
  final Widget center;
  const StatRing({super.key, required this.percent, required this.center, this.size = 104});
  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: Size(size, size), painter: _RingPainter(p)),
        center,
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  _RingPainter(this.percent);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * 0.07;
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.pineSoft
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(stroke / 2), 0, math.pi * 2, false, bgPaint);
    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.pine
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(stroke / 2), -math.pi / 2, math.pi * 2 * percent, false, fgPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.percent != percent;
}

