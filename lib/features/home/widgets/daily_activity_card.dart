import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Today's steps ring + distance card, with the sensor-fallback simulate row.
class DailyActivityCard extends StatelessWidget {
  final AppController controller;
  const DailyActivityCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final todaySteps = controller.todaySteps;
    final goalFrac = controller.dailyGoal == 0 ? 0.0 : todaySteps / controller.dailyGoal;
    final hasActive = controller.activeExpedition != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader(title: "Today's Activity"),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: Container(
            decoration: cardDecoration(radius: 20),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
            child: Column(children: [
              StatRing(
                percent: goalFrac,
                size: 96,
                center: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(fmtInt(todaySteps), style: numStyle(19)),
                  Text('steps', style: bodyStyle(11, color: AppColors.muted)),
                ]),
              ),
              const SizedBox(height: 10),
              Text('Steps today', style: bodyStyle(13.5, weight: FontWeight.w600)),
              Text('Goal ${fmtInt(controller.dailyGoal)}', style: bodyStyle(12, color: AppColors.muted)),
            ]),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Container(
            decoration: cardDecoration(radius: 20),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.directions_walk, color: AppColors.accent, size: 20),
                ),
              ]),
              const SizedBox(height: 14),
              Text('${fmtKm(controller.todayKm)} km', style: numStyle(24)),
              Text('covered today', style: bodyStyle(12.5, color: AppColors.muted)),
              const SizedBox(height: 10),
              Text(
                hasActive ? '+${fmtKm(controller.todayKm)} km added to expedition' : 'Start an expedition to convert steps into kilometres',
                style: bodyStyle(12, color: AppColors.pine, weight: FontWeight.w600, height: 1.35),
              ),
            ]),
          ),
        ),
      ]),
      const SizedBox(height: 10),
      if (!controller.pedometerAvailable)
        Row(children: [
          const Icon(Icons.info_outline, size: 15, color: AppColors.muted),
          const SizedBox(width: 6),
          Expanded(child: Text(controller.pedometerStatus ?? 'Step sensor connecting…', style: bodyStyle(12, color: AppColors.muted))),
          TextButton(
            onPressed: () => controller.simulateSteps(1000),
            child: Text('Simulate +1,000 steps', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.accent)),
          ),
        ]),
    ]);
  }
}
