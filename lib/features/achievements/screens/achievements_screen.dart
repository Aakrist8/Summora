import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/features/achievements/widgets/achievements_grid.dart';

class AchievementsScreen extends StatelessWidget {
  final AppController controller;
  const AchievementsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Achievements', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            Text('${controller.achievements.length} of ${allAchievements.length} unlocked',
                style: bodyStyle(14, color: AppColors.muted)),
            const SizedBox(height: 18),
            AchievementsGrid(controller: controller),
          ],
        ),
      ),
    );
  }
}
