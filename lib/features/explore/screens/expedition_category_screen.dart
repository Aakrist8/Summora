import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/models/expedition_model.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/explore/screens/expedition_detail_screen.dart';
import 'package:summora/shared/widgets/expedition_card.dart';

/// Full list for one expedition category (pushed from Explore category cards).
class ExpeditionCategoryScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Expedition> expeditions;
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ExpeditionCategoryScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.expeditions,
    required this.controller,
    required this.onGoTab,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(title, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(subtitle, style: bodyStyle(14.5, color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 18),
          if (expeditions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(children: [
                const Icon(Icons.explore_outlined, size: 44, color: AppColors.stone),
                const SizedBox(height: 12),
                Text('No expeditions here yet', style: displayStyle(18)),
              ]),
            )
          else
            for (final e in expeditions) ...[
              ExpeditionCard(
                expedition: e,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExpeditionDetailScreen(expedition: e, controller: controller, onGoTab: onGoTab)),
                ),
              ),
              const SizedBox(height: 18),
            ],
        ],
      ),
    );
  }
}
