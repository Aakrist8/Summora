import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/activity/screens/activity_screen.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/features/achievements/widgets/achievements_grid.dart';
import 'package:summora/features/history/widgets/expedition_history_list.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Activity + expedition history + achievements as embeddable sections
/// (used inside the Profile tab, and by the standalone History page).
class HistorySections extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const HistorySections({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader(title: 'Activity', subtitle: 'Last 14 days'),
      const SizedBox(height: 12),
      ActivitySummaryCard(controller: controller),
      const SizedBox(height: 24),
      const SectionHeader(title: 'Expedition History', subtitle: 'Every adventure you have started'),
      const SizedBox(height: 12),
      ExpeditionHistoryList(controller: controller, onGoTab: onGoTab),
      const SizedBox(height: 12),
      SectionHeader(title: 'Achievements', subtitle: '${controller.achievements.length} of ${allAchievements.length} unlocked'),
      const SizedBox(height: 14),
      AchievementsGrid(controller: controller),
    ]);
  }
}

class HistoryScreen extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const HistoryScreen({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('History', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [HistorySections(controller: controller, onGoTab: onGoTab)],
        ),
      ),
    );
  }
}
