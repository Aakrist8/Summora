import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/models/achievement_model.dart';

class AchievementBadge extends StatelessWidget {
  final AchievementDef def;
  final bool unlocked;
  const AchievementBadge({super.key, required this.def, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: unlocked ? AppColors.pine : Colors.white,
          border: Border.all(color: unlocked ? AppColors.accent : AppColors.border, width: unlocked ? 2 : 1.5),
        ),
        child: Icon(def.icon, size: 27, color: unlocked ? Colors.white : AppColors.stone),
      ),
      const SizedBox(height: 8),
      Text(def.title, textAlign: TextAlign.center, style: bodyStyle(12.5, weight: FontWeight.w600, color: unlocked ? AppColors.pineDark : AppColors.muted, height: 1.2)),
    ]);
  }
}

