import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';

import 'package:summora/app.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/activity/services/background_step_sync.dart';
import 'package:summora/features/activity/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Phase 2: background step sync (Android WorkManager; iOS BGTask is
  // configured in Info.plist and registered from a Mac build).
  if (Platform.isAndroid) {
    try {
      await Workmanager().initialize(backgroundStepSyncDispatcher);
    } catch (_) {}
  }

  final controller = AppController();
  await controller.init();

  try {
    await NotificationService.init();
  } catch (_) {}
  controller.onCheckpointUnlocked = (expedition, checkpoint) {
    if (controller.notificationsEnabled) {
      unawaited(NotificationService.showCheckpoint(
        expeditionName: expedition.name,
        checkpointName: checkpoint.name,
        km: checkpoint.km,
      ));
    }
  };
  controller.onExpeditionCompleted = (expedition) {
    if (controller.notificationsEnabled) {
      unawaited(NotificationService.showCompleted(expeditionName: expedition.name));
    }
  };

  if (Platform.isAndroid && controller.backgroundSyncEnabled) {
    try {
      await BackgroundStepSync.register();
    } catch (_) {}
  }
  if (controller.dailyReminderEnabled) {
    try {
      await NotificationService.scheduleDailyReminder();
    } catch (_) {}
  }

  runApp(SummitTrailApp(controller: controller));
}
