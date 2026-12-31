
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/features/journey/widgets/expedition_progress.dart';
import 'package:summora/features/journey/widgets/route_visualization.dart';

class ActiveExpeditionScreen extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ActiveExpeditionScreen({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final exp = controller.activeExpedition!;
        final km = controller.activeKm;
        final run = controller.activeRun!;
        final next = exp.nextCheckpointAfter(km);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text('MY JOURNEY', style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.accent, letterSpacing: 1.4)),
            const SizedBox(height: 6),
            Text(exp.name, style: displayStyle(29)),
            const SizedBox(height: 3),
            Text('${exp.region} • ${fmtKm(exp.totalKm)} km total', style: bodyStyle(14, color: AppColors.muted)),
            const SizedBox(height: 12),
            ExpeditionProgressSummary(expedition: exp, km: km),
            const SizedBox(height: 14),
            TrailMap(expedition: exp, trailKm: km, run: run, controller: controller),
            const SizedBox(height: 16),
            // Today walking card
            Container(
              decoration: cardDecoration(radius: 20),
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Icon(Icons.directions_walk, color: AppColors.pine, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("Today's Walking: ${fmtInt(controller.todaySteps)} steps", style: bodyStyle(14.5, weight: FontWeight.w700)),
                      Text('(+${fmtKm(controller.todayKm)} km added to expedition)', style: bodyStyle(12.5, color: AppColors.muted)),
                    ]),
                  ),
                  const Icon(Icons.keyboard_arrow_up, color: AppColors.muted),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (controller.dailyGoal == 0 ? 0.0 : controller.todaySteps / controller.dailyGoal).clamp(0.0, 1.0).toDouble(),
                    minHeight: 6,
                    backgroundColor: AppColors.pineSoft,
                    valueColor: const AlwaysStoppedAnimation(AppColors.pine),
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Text(
                    next == null ? 'Final destination reached — congratulations!' : 'Next: ${next.name} in ${fmtKm(next.km - km)} km',
                    style: bodyStyle(12.5, color: AppColors.muted, weight: FontWeight.w600),
                  ),
                  const Spacer(),
                  if (!controller.pedometerAvailable)
                    TextButton(
                      onPressed: () => controller.simulateSteps(1000),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      child: Text('Simulate +1,000 steps', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.accent)),
                    ),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            ExpeditionStatsRow(expedition: exp, km: km, unlockedCount: run.unlockedCheckpointIds.length),
          ],
        );
      },
    );
  }

}

