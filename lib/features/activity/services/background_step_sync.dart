import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

/// WorkManager entry point (must be a top-level function).
@pragma('vm:entry-point')
void backgroundStepSyncDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == BackgroundStepSync.taskName) {
      await BackgroundStepSync.run();
    }
    return true;
  });
}

/// Periodic (15 min) background step sync.
///
/// The device step counter is cumulative since boot, so each sync only
/// needs one fresh reading: the delta against the persisted baseline is
/// the steps walked since the last claim — whether claimed by the
/// foreground pedometer stream or by a background sync while the app was
/// closed. Claimed background steps are stored per-day in SharedPreferences
/// and merged into the expedition totals by AppController when it next runs.
class BackgroundStepSync {
  static const String taskName = 'summoraStepSync';
  static const String uniqueName = 'summora_step_sync';

  static const String keyLastRaw = 'bg_last_raw_steps';
  static const String keyPending = 'bg_pending_by_day';
  static const String keyStatus = 'bg_status';
  static const String keyLastSync = 'bg_last_sync_at';

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Pure delta logic (unit-tested): first reading is baseline-only;
  /// a smaller raw value means the device rebooted, so all of it counts.
  static int computeDelta(int? lastRaw, int raw) {
    if (lastRaw == null) return 0;
    return raw >= lastRaw ? raw - lastRaw : raw;
  }

  static Map<String, int> addPending(Map<String, int> pending, String day, int delta) {
    if (delta <= 0) return pending;
    return {...pending, day: (pending[day] ?? 0) + delta};
  }

  static String encodePending(Map<String, int> pending) => jsonEncode(pending);

  static Map<String, int> decodePending(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  /// Atomically-ish claim the steps represented by [raw]: returns the delta
  /// since the shared persisted baseline and advances that baseline.
  /// Used by both the foreground stream and background syncs so steps are
  /// never counted twice.
  static Future<int> claimDelta(int raw, {SharedPreferences? prefs}) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final last = p.getInt(keyLastRaw);
    await p.setInt(keyLastRaw, raw);
    return computeDelta(last, raw);
  }

  /// One background sync pass: read the hardware step counter once,
  /// claim the delta into the pending-by-day store, record status/time.
  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final event = await Pedometer.stepCountStream.first.timeout(const Duration(seconds: 20));
      final delta = await claimDelta(event.steps, prefs: prefs);
      if (delta > 0) {
        final pending = addPending(decodePending(prefs.getString(keyPending)), dayKey(DateTime.now()), delta);
        await prefs.setString(keyPending, encodePending(pending));
      }
      await prefs.setString(keyStatus, 'ok');
    } catch (_) {
      try {
        await prefs?.setString(keyStatus, 'sensor_unavailable');
      } catch (_) {}
    } finally {
      try {
        await prefs?.setString(keyLastSync, DateTime.now().toIso8601String());
      } catch (_) {}
    }
  }

  static Future<void> register() async {
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  static Future<void> unregister() async {
    await Workmanager().cancelByUniqueName(uniqueName);
  }
}
