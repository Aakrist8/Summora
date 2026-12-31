import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/models/run_record.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/explore/screens/expedition_detail_screen.dart';

/// Past-expedition rows (extracted from the old History screen so the
/// same list can live inside Profile).
class ExpeditionHistoryList extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ExpeditionHistoryList({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    final runs = controller.runs.reversed.toList();
    if (runs.isEmpty) {
      return Container(
        decoration: cardDecoration(radius: 20),
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Icon(Icons.terrain_outlined, size: 34, color: AppColors.stone),
          const SizedBox(height: 10),
          Text('No expeditions yet', style: bodyStyle(15, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Completed and past expeditions will appear here.', style: bodyStyle(13, color: AppColors.muted)),
          const SizedBox(height: 12),
          TextButton(onPressed: () => onGoTab(1), child: Text('Explore expeditions', style: bodyStyle(13.5, color: AppColors.accent, weight: FontWeight.w700))),
        ]),
      );
    }
    return Column(children: [
      for (final run in runs) ...[
        _runCard(context, run),
        const SizedBox(height: 12),
      ],
    ]);
  }

  Widget _runCard(BuildContext context, RunRecord run) {
    final exp = expeditionById(run.expeditionId);
    final statusLabel = run.isCompleted ? 'Completed' : (run.isActive ? 'In progress' : 'Paused');
    final statusColor = run.isCompleted ? AppColors.pine : (run.isActive ? AppColors.accent : AppColors.muted);
    return GestureDetector(
      onTap: () {
        if (run.isActive) {
          onGoTab(2); // Journey (middle tab)
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ExpeditionDetailScreen(expedition: exp, controller: controller, onGoTab: onGoTab)),
          );
        }
      },
      child: Container(
        decoration: cardDecoration(radius: 20),
        clipBehavior: Clip.antiAlias,
        child: Row(children: [
          NetworkPhoto(url: exp.coverUrl, width: 92, height: 92),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(exp.name, style: displayStyle(16.5)),
                const SizedBox(height: 3),
                Text('${fmtDate(run.startDate)}${run.endDate != null ? ' — ${fmtDate(run.endDate!)}' : ''}',
                    style: bodyStyle(12, color: AppColors.muted)),
                const SizedBox(height: 6),
                Text('${fmtKm(run.kmCovered)} of ${fmtKm(exp.totalKm)} km • ${run.unlockedCheckpointIds.length}/${exp.checkpoints.length} checkpoints',
                    style: bodyStyle(12, color: AppColors.pineDark, weight: FontWeight.w600)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Pill(text: statusLabel, bg: statusColor.withValues(alpha: 0.13), fg: statusColor),
          ),
        ]),
      ),
    );
  }
}
