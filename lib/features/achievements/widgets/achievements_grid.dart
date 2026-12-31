import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/features/achievements/widgets/achievement_badge.dart';

/// Trophy-case grid: unlocked badges in pine/terracotta, locked ones muted.
class AchievementsGrid extends StatelessWidget {
  final AppController controller;
  const AchievementsGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 18,
      crossAxisSpacing: 10,
      childAspectRatio: 0.78,
      children: [
        for (final def in allAchievements)
          Column(children: [
            AchievementBadge(def: def, unlocked: controller.achievements.containsKey(def.id)),
            const SizedBox(height: 5),
            Text(def.description,
                textAlign: TextAlign.center, style: bodyStyle(10, color: AppColors.muted, height: 1.3)),
            if (controller.achievements[def.id] != null)
              Text(fmtDate(DateTime.parse(controller.achievements[def.id]!)),
                  style: bodyStyle(9.5, color: AppColors.accent, weight: FontWeight.w600)),
          ]),
      ],
    );
  }
}
