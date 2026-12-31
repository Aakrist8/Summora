import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/constants/app_assets.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';

/// Hero photo card: the active expedition with progress, or an invitation
/// to choose the next expedition when none is active.
class CurrentExpeditionCard extends StatelessWidget {
  final AppController controller;
  final VoidCallback onTapActive;
  final VoidCallback onTapExplore;
  const CurrentExpeditionCard({super.key, required this.controller, required this.onTapActive, required this.onTapExplore});

  @override
  Widget build(BuildContext context) {
    final active = controller.activeExpedition;
    if (active == null) {
      return GestureDetector(
        onTap: onTapExplore,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            NetworkPhoto(url: img(everestCover), height: 216, width: double.infinity),
            Container(
              height: 216,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withValues(alpha: 0.62)], begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0.35, 1]),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Your next expedition awaits', style: GoogleFonts.fraunces(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Everest Base Camp • Annapurna • Langtang and more', style: bodyStyle(13, color: Colors.white.withValues(alpha: 0.88))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
                  child: Text('Choose an expedition', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ]),
            ),
          ]),
        ),
      );
    }

    final km = controller.activeKm;
    final nextCp = active.nextCheckpointAfter(km);
    return GestureDetector(
      onTap: onTapActive,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: [
          BoxShadow(color: AppColors.pine.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8)),
        ]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            NetworkPhoto(url: active.coverUrl, height: 216, width: double.infinity),
            Container(
              height: 216,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.62)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(active.name, style: GoogleFonts.fraunces(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 3),
                Text('${active.region} • ${fmtKm(active.totalKm)} km total',
                    style: bodyStyle(13, color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(999)),
                    child: Text(
                        '${fmtKm(km)} km completed • ${fmtKm(active.totalKm - km)} km left • ${(km / active.totalKm * 100).round()}%',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                  if (nextCp != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
                      child: Text('Next: ${nextCp.name} (${fmtKm(nextCp.km - km)} km)',
                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                ]),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (km / active.totalKm).clamp(0, 1),
                    minHeight: 5,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
