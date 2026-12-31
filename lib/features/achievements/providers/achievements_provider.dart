import 'package:flutter/foundation.dart';

import 'package:summora/data/models/achievement_model.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';

class AchievementsProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  AchievementsProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  int get unlockedCount => _controller.achievements.length;
  int get totalCount => allAchievements.length;
  bool isUnlocked(String id) => _controller.achievements.containsKey(id);
  List<AchievementDef> get unlocked =>
      allAchievements.where((a) => isUnlocked(a.id)).toList();

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
