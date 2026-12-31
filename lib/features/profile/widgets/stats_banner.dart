import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';

class StatsBanner extends StatelessWidget {
  final AppController controller;
  const StatsBanner({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.pine, borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(children: [
        _stat('${controller.totalExpeditionsCompleted}', 'Expeditions'),
        _divider(),
        _stat('${controller.totalCheckpointsUnlocked}', 'Checkpoints'),
        _divider(),
        _stat('${fmtKm(controller.lifetimeKm)} km', 'Total walked'),
      ]),
    );
  }

  Widget _divider() => Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.25));

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(children: [
        Text(value, style: GoogleFonts.inter(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 3),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.75))),
      ]),
    );
  }
}
