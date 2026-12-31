import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/models/expedition_model.dart';

class ExpeditionCard extends StatelessWidget {
  final Expedition expedition;
  final VoidCallback onTap;
  const ExpeditionCard({super.key, required this.expedition, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = expedition;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(radius: 24),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            NetworkPhoto(url: e.coverUrl, height: 175, width: double.infinity),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                child: Text(e.type == ExpeditionType.realWorld ? 'Real-World' : 'Custom Challenge',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.pine)),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: e.difficulty.color, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text(e.difficulty.label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                ]),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 17),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.name, style: displayStyle(21)),
              const SizedBox(height: 3),
              Text(e.region, style: bodyStyle(13, color: AppColors.muted)),
              const SizedBox(height: 12),
              Row(children: [
                _miniStat(Icons.straighten, '${fmtKm(e.totalKm)} km'),
                _miniStat(Icons.schedule_outlined, '~${e.estimatedDays} days'),
                _miniStat(Icons.landscape_outlined, '${fmtInt(e.maxElevationM)} m'),
                const Spacer(),
                const Icon(Icons.arrow_forward, size: 17, color: AppColors.accent),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(text, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.pineDark)),
      ]),
    );
  }
}

