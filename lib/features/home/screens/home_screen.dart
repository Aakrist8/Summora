import 'package:flutter/material.dart';

import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/home/widgets/current_expedition_card.dart';
import 'package:summora/features/home/widgets/daily_activity_card.dart';
import 'package:summora/features/home/widgets/greeting_header.dart';
import 'package:summora/features/home/widgets/next_checkpoint_card.dart';
import 'package:summora/features/home/widgets/recent_achievements.dart';
import 'package:summora/features/journey/screens/checkpoint_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppController controller;
  final VoidCallback onOpenProfile;
  final void Function(int tab) onGoTab;
  const HomeScreen({super.key, required this.controller, required this.onOpenProfile, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final lastUnlock = controller.lastUnlock;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            GreetingHeader(
              controller: controller,
              onOpenProfile: onOpenProfile,
              onSearch: () => onGoTab(1),
            ),
            const SizedBox(height: 20),
            CurrentExpeditionCard(
              controller: controller,
              onTapActive: () => onGoTab(2),
              onTapExplore: () => onGoTab(1),
            ),
            const SizedBox(height: 22),
            DailyActivityCard(controller: controller),
            const SizedBox(height: 20),
            NextCheckpointCard(
              lastUnlock: lastUnlock,
              onView: lastUnlock == null ? null : () => showCheckpointModal(context, controller, lastUnlock),
            ),
            const SizedBox(height: 22),
            RecentAchievements(controller: controller),
          ],
        );
      },
    );
  }
}
