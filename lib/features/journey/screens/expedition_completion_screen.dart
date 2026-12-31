import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/data/models/models.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/shared/widgets/primary_button.dart';

class ExpeditionCompletionScreen extends StatelessWidget {
  final Expedition expedition;
  final RunRecord run;
  final void Function(int tab) onGoTab;
  const ExpeditionCompletionScreen({super.key, required this.expedition, required this.run, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    final days = run.endDate == null ? 0 : run.endDate!.difference(run.startDate).inDays + 1;
    return Scaffold(
      backgroundColor: AppColors.pineDark,
      body: TopoBackground(
        seed: 11,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                  boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.5), blurRadius: 32)],
                ),
                child: const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 52),
              ),
              const SizedBox(height: 26),
              Text('EXPEDITION COMPLETE', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.accent, letterSpacing: 2)),
              const SizedBox(height: 10),
              Text(expedition.name, style: GoogleFonts.fraunces(fontSize: 34, fontWeight: FontWeight.w600, color: Colors.white, height: 1.15), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text('You walked every step of the route in the real world.', style: bodyStyle(15, color: Colors.white.withValues(alpha: 0.75), height: 1.5), textAlign: TextAlign.center),
              const SizedBox(height: 28),
              Container(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.14))),
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(children: [
                  _stat('${fmtKm(run.kmCovered)} km', 'Distance'),
                  _divider(),
                  _stat('$days ${days == 1 ? 'day' : 'days'}', 'Journey'),
                  _divider(),
                  _stat('${run.unlockedCheckpointIds.length}', 'Checkpoints'),
                ]),
              ),
              const SizedBox(height: 14),
              Text('Completed ${run.endDate == null ? '' : fmtDate(run.endDate!)}', style: bodyStyle(13.5, color: Colors.white.withValues(alpha: 0.6))),
              const Spacer(),
              PrimaryButton(
                text: 'View Journey History',
                icon: Icons.history,
                onPressed: () {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  onGoTab(4);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.popUntil(context, (r) => r.isFirst);
                    onGoTab(1);
                  },
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: const Text('Explore Next Expedition'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 38, color: Colors.white.withValues(alpha: 0.18));

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(children: [
        Text(value, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.65))),
      ]),
    );
  }
}
