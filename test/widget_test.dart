import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/data/models/models.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/features/achievements/widgets/achievement_badge.dart';

void main() {
  test('expedition data is consistent', () {
    expect(allExpeditions.length, greaterThanOrEqualTo(7));
    for (final e in allExpeditions) {
      expect(e.checkpoints.first.km, 0, reason: '${e.id} should start at 0 km');
      expect(e.checkpoints.last.km, e.totalKm, reason: '${e.id} should end at total km');
      for (int i = 1; i < e.checkpoints.length; i++) {
        expect(e.checkpoints[i].km, greaterThan(e.checkpoints[i - 1].km),
            reason: '${e.id} checkpoints must be in ascending order');
      }
      expect(e.nextCheckpointAfter(e.totalKm), isNull);
      expect(e.nextCheckpointAfter(-1), e.checkpoints.first);
    }
    expect(allAchievements.map((a) => a.id).toSet().length, allAchievements.length);
  });

  testWidgets('StatRing shows centre label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatRing(percent: 0.5, center: const Text('5,000')),
        ),
      ),
    );
    expect(find.text('5,000'), findsOneWidget);
    expect(find.byType(StatRing), findsOneWidget);
  });

  testWidgets('AchievementBadge renders locked and unlocked states', (tester) async {
    final def = allAchievements.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(children: [
            AchievementBadge(def: def, unlocked: true),
            AchievementBadge(def: def, unlocked: false),
          ]),
        ),
      ),
    );
    expect(find.text(def.title), findsNWidgets(2));
    expect(find.byIcon(def.icon), findsNWidgets(2));
  });

  test('difficulty labels exist for every level', () {
    for (final d in Difficulty.values) {
      expect(d.label, isNotEmpty);
    }
  });
}
