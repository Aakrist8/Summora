import 'package:flutter/foundation.dart';

import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/activity/models/activity_day.dart';

class ActivityProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  ActivityProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  List<ActivityDay> get last14Days => buildLastDays(_controller.dailySteps);
  int get averageSteps {
    final days = last14Days;
    if (days.isEmpty) return 0;
    return days.fold<int>(0, (a, d) => a + d.steps) ~/ days.length;
  }

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
