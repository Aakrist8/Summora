import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summora/core/constants/app_assets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/activity/services/background_step_sync.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('computeDelta handles baseline, normal walk and reboot', () {
    expect(BackgroundStepSync.computeDelta(null, 5000), 0);
    expect(BackgroundStepSync.computeDelta(5000, 6500), 1500);
    expect(BackgroundStepSync.computeDelta(6500, 300), 300);
  });

  test('claimDelta advances the shared baseline exactly once', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(await BackgroundStepSync.claimDelta(1000, prefs: prefs), 0);
    expect(await BackgroundStepSync.claimDelta(2500, prefs: prefs), 1500);
    expect(await BackgroundStepSync.claimDelta(2800, prefs: prefs), 300);
    expect(prefs.getInt(BackgroundStepSync.keyLastRaw), 2800);
  });

  test('pending-by-day encode/decode and accumulation', () {
    var pending = BackgroundStepSync.decodePending(null);
    expect(pending, isEmpty);
    pending = BackgroundStepSync.addPending(pending, '2026-12-31', 1000);
    pending = BackgroundStepSync.addPending(pending, '2026-12-31', 500);
    pending = BackgroundStepSync.addPending(pending, '2027-01-01', 250);
    final roundTrip = BackgroundStepSync.decodePending(BackgroundStepSync.encodePending(pending));
    expect(roundTrip, {'2026-12-31': 1500, '2027-01-01': 250});
    expect(BackgroundStepSync.decodePending('not json'), isEmpty);
  });

  test('mergeBackgroundPending credits seeded background steps to today', () async {
    final today = AppController.dayKey(DateTime.now());
    SharedPreferences.setMockInitialValues({
      BackgroundStepSync.keyPending: '{"$today": 4000}',
    });
    final c = AppController();
    await c.init();
    await c.mergeBackgroundPending();
    expect(c.todaySteps, 4000);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(BackgroundStepSync.keyPending), isNull);
    c.dispose();
  });

  test('all bundled offline photos exist on disk', () {
    const ids = [
      everestCover,
      annapurnaCover,
      langtangCover,
      manasluCover,
      lakeCover,
      ridgeCover,
      nightCover,
      valleyCover,
      peakCover,
      mistCover,
      forestCover,
      alpsCover,
      hikerCover,
      sunsetCover,
    ];
    for (final id in ids) {
      final f = File('assets/images/$id.jpg');
      expect(f.existsSync(), isTrue, reason: 'missing bundled asset $id');
      expect(f.lengthSync(), greaterThan(10000), reason: 'asset too small: $id');
    }
  });
}
