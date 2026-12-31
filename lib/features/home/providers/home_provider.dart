import 'package:flutter/foundation.dart';

import 'package:summora/data/repositories/app_controller.dart';

/// Home dashboard derived values, forwarding AppController changes.
class HomeProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  HomeProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  int get todaySteps => _controller.todaySteps;
  double get todayKm => _controller.todayKm;
  double get goalFraction =>
      _controller.dailyGoal == 0 ? 0 : _controller.todaySteps / _controller.dailyGoal;
  double get lifetimeKm => _controller.lifetimeKm;

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
