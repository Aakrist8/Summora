import 'package:flutter/foundation.dart';

import 'package:summora/data/repositories/app_controller.dart';

class ProfileProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  ProfileProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  String get name => _controller.userName;
  String get initials => _controller.initials;
  double get lifetimeKm => _controller.lifetimeKm;
  int get checkpoints => _controller.totalCheckpointsUnlocked;
  int get expeditions => _controller.totalExpeditionsCompleted;

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
