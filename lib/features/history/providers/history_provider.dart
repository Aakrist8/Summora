import 'package:flutter/foundation.dart';

import 'package:summora/data/models/run_record.dart';
import 'package:summora/data/repositories/app_controller.dart';

class HistoryProvider extends ChangeNotifier {
  final AppController _controller;
  late final void Function() _forward;

  HistoryProvider(this._controller) {
    _forward = () => notifyListeners();
    _controller.addListener(_forward);
  }

  List<RunRecord> get runs => _controller.runs.reversed.toList();
  int get completedCount => _controller.totalExpeditionsCompleted;

  @override
  void dispose() {
    _controller.removeListener(_forward);
    super.dispose();
  }
}
