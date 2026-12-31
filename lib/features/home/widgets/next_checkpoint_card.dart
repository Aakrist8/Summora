import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/models/run_record.dart';

/// Latest unlocked checkpoint strip (or a hint when none yet).
class NextCheckpointCard extends StatelessWidget {
  final PendingUnlock? lastUnlock;
  final VoidCallback? onView;
  const NextCheckpointCard({super.key, required this.lastUnlock, this.onView});

  @override
  Widget build(BuildContext context) {
    final unlock = lastUnlock;
    if (unlock == null) {
      return Container(
        decoration: cardDecoration(radius: 20),
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
            child: const Icon(Icons.flag_outlined, color: AppColors.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your first checkpoint awaits', style: bodyStyle(15, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('Start an expedition and walk to unlock your first digital postcard.', style: bodyStyle(12.5, color: AppColors.muted, height: 1.4)),
          ])),
        ]),
      );
    }
    return Container(
      decoration: cardDecoration(radius: 20),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: NetworkPhoto(url: unlock.checkpoint.imageUrl, width: 58, height: 58),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('LATEST MILESTONE', style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.accent, letterSpacing: 1.1)),
          const SizedBox(height: 3),
          Text('${unlock.checkpoint.name} reached', style: bodyStyle(15, weight: FontWeight.w700)),
          Text('${unlock.expedition.name} • ${fmtKm(unlock.checkpoint.km)} km', style: bodyStyle(12.5, color: AppColors.muted)),
        ])),
        TextButton(
          onPressed: onView,
          child: Text('View', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.pine)),
        ),
      ]),
    );
  }
}
