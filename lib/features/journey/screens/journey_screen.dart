import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/journey/screens/active_expedition_screen.dart';
import 'package:summora/shared/widgets/primary_button.dart';

/// My Journey tab entry point: empty state when no expedition is active,
/// otherwise the live topographic trail map.
class JourneyScreen extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const JourneyScreen({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.activeExpedition == null) {
          return TopoBackground(
            seed: 3,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(color: AppColors.pineSoft, shape: BoxShape.circle),
                    child: const Icon(Icons.route_outlined, size: 40, color: AppColors.pine),
                  ),
                  const SizedBox(height: 20),
                  Text('No active expedition', style: displayStyle(24), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('Choose a mountain journey and your everyday steps will carry you along its route.',
                      style: bodyStyle(14.5, color: AppColors.muted, height: 1.5), textAlign: TextAlign.center),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 230,
                    child: PrimaryButton(text: 'Explore Expeditions', icon: Icons.explore_outlined, onPressed: () => onGoTab(1)),
                  ),
                ]),
              ),
            ),
          );
        }
        return ActiveExpeditionScreen(controller: controller, onGoTab: onGoTab);
      },
    );
  }
}
