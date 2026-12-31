import 'package:summora/data/models/expedition_model.dart';

enum ExpeditionFilter { all, himalayas, custom, easy, moderate, challenging }

extension ExpeditionFilterX on ExpeditionFilter {
  String get label => switch (this) {
        ExpeditionFilter.all => 'All',
        ExpeditionFilter.himalayas => 'Himalayas',
        ExpeditionFilter.custom => 'Custom Challenges',
        ExpeditionFilter.easy => 'Easy',
        ExpeditionFilter.moderate => 'Moderate',
        ExpeditionFilter.challenging => 'Challenging',
      };

  bool matches(Expedition e, String query) {
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      if (!e.name.toLowerCase().contains(q) && !e.region.toLowerCase().contains(q)) return false;
    }
    return switch (this) {
      ExpeditionFilter.all => true,
      ExpeditionFilter.himalayas => e.type == ExpeditionType.realWorld,
      ExpeditionFilter.custom => e.type == ExpeditionType.custom,
      ExpeditionFilter.easy => e.difficulty == Difficulty.easy,
      ExpeditionFilter.moderate => e.difficulty == Difficulty.moderate,
      ExpeditionFilter.challenging => e.difficulty == Difficulty.challenging || e.difficulty == Difficulty.extreme,
    };
  }
}
