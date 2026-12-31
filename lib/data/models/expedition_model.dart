import 'package:flutter/material.dart';

enum ExpeditionType { realWorld, custom }

enum Difficulty { easy, moderate, challenging, extreme }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
        Difficulty.easy => 'Easy',
        Difficulty.moderate => 'Moderate',
        Difficulty.challenging => 'Challenging',
        Difficulty.extreme => 'Extreme',
      };

  Color get color => switch (this) {
        Difficulty.easy => const Color(0xFF5B8C5A),
        Difficulty.moderate => const Color(0xFFD9A441),
        Difficulty.challenging => const Color(0xFFD96B43),
        Difficulty.extreme => const Color(0xFFB0413E),
      };
}

class Checkpoint {
  final String id;
  final String name;
  final double km; // cumulative distance from start
  final int elevationM;
  final String tagline;
  final String story;
  final String imageUrl;

  const Checkpoint({
    required this.id,
    required this.name,
    required this.km,
    required this.elevationM,
    required this.tagline,
    required this.story,
    required this.imageUrl,
  });
}

class Expedition {
  final String id;
  final String name;
  final String region;
  final ExpeditionType type;
  final double totalKm;
  final int estimatedDays;
  final Difficulty difficulty;
  final int maxElevationM;
  final String description;
  final String coverUrl;
  final List<Checkpoint> checkpoints;

  const Expedition({
    required this.id,
    required this.name,
    required this.region,
    required this.type,
    required this.totalKm,
    required this.estimatedDays,
    required this.difficulty,
    required this.maxElevationM,
    required this.description,
    required this.coverUrl,
    required this.checkpoints,
  });

  Checkpoint? checkpointAt(double km) {
    Checkpoint? found;
    for (final c in checkpoints) {
      if (c.km <= km) found = c;
    }
    return found;
  }

  Checkpoint? nextCheckpointAfter(double km) {
    for (final c in checkpoints) {
      if (c.km > km) return c;
    }
    return null;
  }
}

