import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/features/journey/models/journey_models.dart';

/// The "25.0 km Completed • 75.0 km Left • 25%" summary pill.
class ExpeditionProgressSummary extends StatelessWidget {
  final Expedition expedition;
  final double km;
  const ExpeditionProgressSummary({super.key, required this.expedition, required this.km});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: AppColors.pineSoft, borderRadius: BorderRadius.circular(999)),
      child: Text(
        '${fmtKm(km)} km Completed  •  ${fmtKm(expedition.totalKm - km)} km Left  •  ${journeyProgressPercent(expedition, km)}%',
        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.pine),
      ),
    );
  }
}

/// Travelled / Remaining / Checkpoints stat row.
class ExpeditionStatsRow extends StatelessWidget {
  final Expedition expedition;
  final double km;
  final int unlockedCount;
  const ExpeditionStatsRow({super.key, required this.expedition, required this.km, required this.unlockedCount});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _cell('Travelled', '${fmtKm(km)} km'),
      _cell('Remaining', '${fmtKm(expedition.totalKm - km)} km'),
      _cell('Checkpoints', '$unlockedCount/${expedition.checkpoints.length}'),
    ]);
  }

  Widget _cell(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: cardDecoration(radius: 16),
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(children: [
          Text(value, style: numStyle(15)),
          const SizedBox(height: 3),
          Text(label, style: bodyStyle(11.5, color: AppColors.muted)),
        ]),
      ),
    );
  }
}
