import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/data/models/run_record.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/journey/screens/checkpoint_detail_screen.dart';

// ---------------- Trail map ----------------

class TrailMap extends StatefulWidget {
  final Expedition expedition;
  final double trailKm;
  final RunRecord run;
  final AppController controller;
  const TrailMap({super.key, required this.expedition, required this.trailKm, required this.run, required this.controller});

  @override
  State<TrailMap> createState() => _TrailMapViewState();
}

class _TrailMapViewState extends State<TrailMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  List<Offset> _points(Size size) {
    final exp = widget.expedition;
    const topPad = 54.0;
    const bottomPad = 58.0;
    final pts = <Offset>[];
    for (final cp in exp.checkpoints) {
      final t = cp.km / exp.totalKm;
      final y = size.height - bottomPad - t * (size.height - bottomPad - topPad);
      final x = size.width / 2 + math.sin(t * math.pi * 2.35) * size.width * 0.27;
      pts.add(Offset(x, y));
    }
    return pts;
  }

  Offset _pointAtKm(Size size, double km) {
    final exp = widget.expedition;
    final t = (km / exp.totalKm).clamp(0.0, 1.0);
    const topPad = 54.0;
    const bottomPad = 58.0;
    final y = size.height - bottomPad - t * (size.height - bottomPad - topPad);
    final x = size.width / 2 + math.sin(t * math.pi * 2.35) * size.width * 0.27;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final exp = widget.expedition;
    final km = widget.trailKm;
    final height = math.max(500.0, exp.checkpoints.length * 108.0);
    final unlocked = widget.run.unlockedCheckpointIds.toSet();

    return Container(
      decoration: cardDecoration(radius: 24),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(builder: (context, constraints) {
          final size = Size(constraints.maxWidth, height);
          final pts = _points(size);
          final current = _pointAtKm(size, km);
          final completedPts = <Offset>[
            for (int i = 0; i < exp.checkpoints.length; i++)
              if (exp.checkpoints[i].km <= km) pts[i],
            current,
          ];
          final next = exp.nextCheckpointAfter(km);
          final nearCheckpoint = pts.any((pt) => (pt - current).distance < 80);

          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: TopoPainter(seed: 7, opacity: 0.07))),
            // decorative terrain icons
            Positioned(left: size.width * 0.14, top: height * 0.32, child: Icon(Icons.landscape_outlined, size: 30, color: AppColors.pine.withValues(alpha: 0.16))),
            Positioned(right: size.width * 0.12, top: height * 0.55, child: Icon(Icons.landscape_outlined, size: 26, color: AppColors.pine.withValues(alpha: 0.14))),
            Positioned(left: size.width * 0.16, top: height * 0.72, child: Icon(Icons.park_outlined, size: 24, color: AppColors.pine.withValues(alpha: 0.15))),
            // trail lines
            Positioned.fill(child: CustomPaint(painter: _TrailPainter(all: pts, done: completedPts))),
            // checkpoint nodes + labels
            for (int i = 0; i < exp.checkpoints.length; i++)
              _node(exp.checkpoints[i], pts[i], size, unlocked.contains(exp.checkpoints[i].id), i == exp.checkpoints.length - 1),
            // current position
            Positioned(
              left: current.dx - 20,
              top: current.dy - 42,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final s = 1 + _pulse.value * 0.18;
                  return Transform.scale(
                    scale: s,
                    child: Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                        BoxShadow(color: AppColors.accent.withValues(alpha: 0.45), blurRadius: 12),
                      ]),
                      child: const Icon(Icons.location_on, color: AppColors.accent, size: 40),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: current.dx > size.width * 0.58 ? (current.dx - 166).clamp(8.0, size.width - 150) : (current.dx + 16).clamp(8.0, size.width - 150),
              top: (current.dy - (nearCheckpoint ? 98 : 34)).clamp(8.0, height - 90),
              child: SizedBox(
                width: 142,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('YOU ARE HERE', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.accent, letterSpacing: 0.8)),
                  Text('${fmtKm(km)} km', style: numStyle(14, color: AppColors.pineDark)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                    child: Text(next == null ? 'Final destination' : '${next.name} in ${fmtKm(next.km - km)} km',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.pineDark)),
                  ),
                ]),
              ),
            ),
          ]);
        }),
      ),
    );
  }

  Widget _node(Checkpoint cp, Offset p, Size size, bool done, bool isFinal) {
    final availLeft = p.dx - 15 - 26 - 8;
    final availRight = size.width - p.dx - 15 - 22 - 8;
    final bool leftSide;
    final double labelWidth;
    if (availLeft >= 110) {
      leftSide = true;
      labelWidth = 122;
    } else if (availRight >= 110) {
      leftSide = false;
      labelWidth = 122;
    } else if (availLeft > availRight) {
      leftSide = true;
      labelWidth = math.max(72, availLeft);
    } else {
      leftSide = false;
      labelWidth = math.max(72, availRight);
    }
    final unlockedDate = widget.controller.unlockDateOf(widget.run.id, cp.id);
    final date = unlockedDate == null ? null : DateTime.tryParse(unlockedDate);
    return Stack(children: [
      Positioned(
        left: p.dx - 15,
        top: p.dy - 15,
        child: GestureDetector(
          onTap: done && date != null
              ? () => showCheckpointModal(context, widget.controller,
                  PendingUnlock(expedition: widget.expedition, checkpoint: cp, runId: widget.run.id))
              : null,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.pine : Colors.white,
              border: Border.all(color: done ? AppColors.pine : AppColors.stone.withValues(alpha: 0.6), width: done ? 2 : 1.5),
            ),
            child: Icon(
              isFinal && !done
                  ? Icons.flag_outlined
                  : done
                      ? Icons.check
                      : Icons.lock_outline,
              size: 15,
              color: done ? Colors.white : AppColors.stone,
            ),
          ),
        ),
      ),
      Positioned(
        left: leftSide ? p.dx - 15 - 26 - labelWidth : p.dx + 15 + 22,
        top: (p.dy - 20).clamp(6.0, size.height - 52),
        child: SizedBox(
          width: labelWidth,
          child: Column(
            crossAxisAlignment: leftSide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(cp.name,
                  textAlign: leftSide ? TextAlign.right : TextAlign.left,
                  style: bodyStyle(14, weight: FontWeight.w700, color: done ? AppColors.pineDark : AppColors.pineDark.withValues(alpha: 0.75), height: 1.15)),
              Text('${fmtKm(cp.km)} km', style: bodyStyle(12, color: AppColors.muted)),
              if (!done)
                Text('${fmtKm((cp.km - widget.trailKm).clamp(0, double.infinity))} km to unlock',
                    style: bodyStyle(10.5, color: AppColors.stone)),
            ],
          ),
        ),
      ),
    ]);
  }
}

class _TrailPainter extends CustomPainter {
  final List<Offset> all;
  final List<Offset> done;
  _TrailPainter({required this.all, required this.done});

  Path _smooth(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length - 1; i++) {
      final mid = Offset((pts[i].dx + pts[i + 1].dx) / 2, (pts[i].dy + pts[i + 1].dy) / 2);
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    if (pts.length > 1) path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // remaining trail: dashed stone
    final dashed = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.stone.withValues(alpha: 0.55);
    final fullPath = _smooth(all);
    canvas.drawPath(fullPath, dashed);
    // completed trail: solid pine over it
    if (done.length > 1) {
      final solid = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = AppColors.pine;
      canvas.drawPath(_smooth(done), solid);
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.all != all || old.done != done;
}
