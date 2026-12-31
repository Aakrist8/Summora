import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/data/models/models.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/shared/widgets/primary_button.dart';
import 'package:summora/shared/widgets/section_header.dart';
import 'package:summora/features/journey/widgets/checkpoint_timeline.dart';

// ---------------- Expedition Detail ----------------

class ExpeditionDetailScreen extends StatelessWidget {
  final Expedition expedition;
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ExpeditionDetailScreen({super.key, required this.expedition, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    final e = expedition;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final active = controller.activeExpedition;
        final isActive = active?.id == e.id;
        final hasActive = controller.activeRun != null;
        final completedBefore = controller.runs.any((r) => r.expeditionId == e.id && r.isCompleted);
        final btnText = isActive ? 'Continue Expedition' : (completedBefore ? 'Start Expedition Again' : 'Start Expedition');

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 290,
                pinned: true,
                backgroundColor: AppColors.pine,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 8),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(fit: StackFit.expand, children: [
                    NetworkPhoto(url: e.coverUrl, width: double.infinity, height: 290),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)], begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0.45, 1]),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 16,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                          child: Text(e.type == ExpeditionType.realWorld ? 'REAL-WORLD EXPEDITION' : 'CUSTOM CHALLENGE',
                              style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.pine, letterSpacing: 0.8)),
                        ),
                        const SizedBox(height: 10),
                        Text(e.name, style: GoogleFonts.fraunces(fontSize: 30, fontWeight: FontWeight.w600, color: Colors.white, height: 1.1)),
                        const SizedBox(height: 3),
                        Text(e.region, style: bodyStyle(14, color: Colors.white.withValues(alpha: 0.88))),
                      ]),
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    // At-a-glance stats
                    Container(
                      decoration: cardDecoration(radius: 20),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Row(children: [
                        _bigStat('${fmtKm(e.totalKm)} km', 'Total distance', Icons.straighten),
                        _vDivider(),
                        _bigStat('~${e.estimatedDays} days', 'Estimated', Icons.schedule_outlined),
                        _vDivider(),
                        _bigStat('${fmtInt(e.maxElevationM)} m', 'Max elevation', Icons.landscape_outlined),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Pill(text: e.difficulty.label, bg: e.difficulty.color.withValues(alpha: 0.14), fg: e.difficulty.color, icon: Icons.signal_cellular_alt),
                      const SizedBox(width: 8),
                      Pill(text: '${e.checkpoints.length} checkpoints', bg: AppColors.pineSoft, fg: AppColors.pine, icon: Icons.flag_outlined),
                      if (completedBefore) ...[
                        const SizedBox(width: 8),
                        const Pill(text: 'Completed', bg: AppColors.pine, fg: Colors.white, icon: Icons.check),
                      ],
                    ]),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'About this expedition'),
                    const SizedBox(height: 10),
                    Text(e.description, style: bodyStyle(15, color: const Color(0xFF35423B), height: 1.6)),
                    const SizedBox(height: 26),
                    const SectionHeader(title: 'Route & Checkpoints', subtitle: 'Unlock each stop with your real-world steps'),
                    const SizedBox(height: 16),
                    CheckpointTimeline(expedition: e, controller: controller),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            child: PrimaryButton(
              text: btnText,
              icon: isActive ? Icons.route_outlined : Icons.play_arrow,
              onPressed: () async {
                if (isActive) {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  onGoTab(2);
                  return;
                }
                if (hasActive) {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: Text('Switch expedition?', style: displayStyle(19)),
                      content: Text(
                          'You have an active expedition in progress. Starting ${e.name} will archive it to your history, and the new expedition will begin at 0 km.',
                          style: bodyStyle(14, color: AppColors.muted, height: 1.5)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Keep current')),
                        TextButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Start new')),
                      ],
                    ),
                  );
                  if (ok != true || !context.mounted) return;
                }
                controller.startExpedition(e);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${e.name} started — every step now counts')) );
                Navigator.popUntil(context, (r) => r.isFirst);
                onGoTab(2);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _vDivider() => Container(width: 1, height: 40, color: AppColors.border);

  Widget _bigStat(String value, String label, IconData icon) {
    return Expanded(
      child: Column(children: [
        Icon(icon, size: 19, color: AppColors.accent),
        const SizedBox(height: 7),
        Text(value, style: numStyle(16)),
        const SizedBox(height: 2),
        Text(label, style: bodyStyle(11.5, color: AppColors.muted)),
      ]),
    );
  }

}
