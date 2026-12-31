import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/data/models/run_record.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/journey/screens/checkpoint_detail_screen.dart';

/// Vertical route timeline used on the expedition detail screen:
/// completed stops (pine check), upcoming stops (distance to unlock),
/// and a "Postcard" action for unlocked checkpoints.
class CheckpointTimeline extends StatelessWidget {
  final Expedition expedition;
  final AppController controller;
  const CheckpointTimeline({super.key, required this.expedition, required this.controller});

  @override
  Widget build(BuildContext context) {
    final e = expedition;
    final activeRun = controller.runs.where((r) => r.expeditionId == e.id && r.isActive).firstOrNull;
    final anyRun = activeRun ?? controller.runs.where((r) => r.expeditionId == e.id).lastOrNull;
    final unlocked = anyRun?.unlockedCheckpointIds.toSet() ?? <String>{};
    final km = anyRun?.kmCovered ?? 0;

    return Column(children: [
      for (int i = 0; i < e.checkpoints.length; i++) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: unlocked.contains(e.checkpoints[i].id) ? AppColors.pine : Colors.white,
                border: Border.all(color: unlocked.contains(e.checkpoints[i].id) ? AppColors.pine : AppColors.border, width: 1.5),
              ),
              child: Icon(
                unlocked.contains(e.checkpoints[i].id) ? Icons.check : Icons.location_on_outlined,
                size: 17,
                color: unlocked.contains(e.checkpoints[i].id) ? Colors.white : AppColors.stone,
              ),
            ),
            if (i < e.checkpoints.length - 1) Container(width: 2, height: 44, color: AppColors.border),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.checkpoints[i].name, style: bodyStyle(15.5, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('${fmtKm(e.checkpoints[i].km)} km • ${fmtInt(e.checkpoints[i].elevationM)} m',
                    style: bodyStyle(12.5, color: AppColors.muted)),
                const SizedBox(height: 3),
                Text(
                  unlocked.contains(e.checkpoints[i].id)
                      ? e.checkpoints[i].tagline
                      : 'Unlocks at ${fmtKm(e.checkpoints[i].km)} km',
                  style: bodyStyle(12.5, color: unlocked.contains(e.checkpoints[i].id) ? AppColors.pine : AppColors.stone),
                ),
              ]),
            ),
          ),
          if (unlocked.contains(e.checkpoints[i].id))
            TextButton(
              onPressed: () {
                if (anyRun == null) return;
                showCheckpointModal(context, controller,
                    PendingUnlock(expedition: e, checkpoint: e.checkpoints[i], runId: anyRun.id));
              },
              child: Text('Postcard', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.accent)),
            ),
        ]),
        if (i < e.checkpoints.length - 1) const SizedBox(height: 2),
      ],
      if (anyRun != null && !anyRun.isCompleted)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text('Your progress on this route: ${fmtKm(km)} of ${fmtKm(e.totalKm)} km',
              style: bodyStyle(12.5, color: AppColors.muted)),
        ),
    ]);
  }
}
