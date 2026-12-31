import 'package:summora/data/models/expedition_model.dart';

double journeyProgressFraction(Expedition expedition, double km) =>
    (km / expedition.totalKm).clamp(0.0, 1.0).toDouble();

int journeyProgressPercent(Expedition expedition, double km) =>
    (journeyProgressFraction(expedition, km) * 100).round();
