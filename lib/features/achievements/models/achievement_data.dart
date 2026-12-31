import 'package:flutter/material.dart';
import 'package:summora/data/models/achievement_model.dart';

final List<AchievementDef> allAchievements = [
  const AchievementDef(id: 'first_steps', title: 'First Steps', description: 'Walk your first 1,000 steps with SummitTrail', icon: Icons.directions_walk),
  const AchievementDef(id: 'first_expedition', title: 'First Expedition', description: 'Start your first virtual expedition', icon: Icons.flag_outlined),
  const AchievementDef(id: 'first_checkpoint', title: 'First Checkpoint', description: 'Unlock your first checkpoint', icon: Icons.location_on_outlined),
  const AchievementDef(id: 'km10', title: '10 Kilometres', description: 'Cover 10 km across your expeditions', icon: Icons.straighten),
  const AchievementDef(id: 'km50', title: '50 Kilometres', description: 'Cover 50 km across your expeditions', icon: Icons.route_outlined),
  const AchievementDef(id: 'km100', title: '100 Kilometres', description: 'Cover 100 km across your expeditions', icon: Icons.terrain_outlined),
  const AchievementDef(id: 'km250', title: '250 Kilometres', description: 'Cover 250 km across your expeditions', icon: Icons.explore_outlined),
  const AchievementDef(id: 'first_finish', title: 'First Finish', description: 'Complete a full expedition', icon: Icons.emoji_events_outlined),
];

AchievementDef achievementById(String id) => allAchievements.firstWhere((a) => a.id == id);
