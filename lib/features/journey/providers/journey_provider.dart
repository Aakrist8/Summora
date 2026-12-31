import 'package:flutter/foundation.dart';

import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/journey/models/journey_models.dart';

class JourneyProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  JourneyProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  Expedition? get expedition => _controller.activeExpedition;
  double get km => _controller.activeKm;
  Checkpoint? get nextCheckpoint =>
      expedition?.nextCheckpointAfter(km);
  int get percent => expedition == null ? 0 : journeyProgressPercent(expedition!, km);

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
