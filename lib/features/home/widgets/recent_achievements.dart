import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Lifetime stats row + most recently earned achievement.
class RecentAchievements extends StatelessWidget {
  final AppController controller;
  const RecentAchievements({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    String? latestId;
    DateTime? latestDate;
    controller.achievements.forEach((id, iso) {
      final d = DateTime.tryParse(iso);
      if (d != null && (latestDate == null || d.isAfter(latestDate!))) {
        latestDate = d;
        latestId = id;
      }
    });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader(title: 'Lifetime', subtitle: 'Your complete adventure so far'),
      const SizedBox(height: 12),
      Row(children: [
        _lifeStat('Total distance', '${fmtKm(controller.lifetimeKm)} km', Icons.route_outlined),
        const SizedBox(width: 12),
        _lifeStat('Checkpoints', '${controller.totalCheckpointsUnlocked}', Icons.location_on_outlined),
        const SizedBox(width: 12),
        _lifeStat('Expeditions done', '${controller.totalExpeditionsCompleted}', Icons.emoji_events_outlined),
      ]),
      if (latestId != null) ...[
        const SizedBox(height: 14),
        Container(
          decoration: cardDecoration(radius: 18),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppColors.pine, shape: BoxShape.circle),
              child: Icon(achievementById(latestId!).icon, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Latest achievement: ${achievementById(latestId!).title}', style: bodyStyle(13.5, weight: FontWeight.w600)),
              Text(fmtDate(latestDate!), style: bodyStyle(12, color: AppColors.muted)),
            ])),
          ]),
        ),
      ],
    ]);
  }

  Widget _lifeStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        decoration: cardDecoration(radius: 18),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(children: [
          Icon(icon, color: AppColors.pine, size: 20),
          const SizedBox(height: 8),
          Text(value, style: numStyle(16)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: bodyStyle(11, color: AppColors.muted, height: 1.25)),
        ]),
      ),
    );
  }
}
