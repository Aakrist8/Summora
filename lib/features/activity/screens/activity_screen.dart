import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/activity/models/activity_day.dart';
import 'package:summora/features/activity/widgets/activity_bar_chart.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Compact activity card embedded in History (today highlighted).
/// Tapping opens the full [ActivityScreen].
class ActivitySummaryCard extends StatelessWidget {
  final AppController controller;
  const ActivitySummaryCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final days = buildLastDays(controller.dailySteps);
        final total = days.fold<int>(0, (a, d) => a + d.steps);
        final avg = days.isEmpty ? 0 : total ~/ days.length;
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityScreen(controller: controller))),
          child: Container(
            decoration: cardDecoration(radius: 20),
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(children: [
              ActivityBarChart(days: days),
              const SizedBox(height: 12),
              Row(children: [
                Text('Average ${fmtInt(avg)} steps / day', style: bodyStyle(13, weight: FontWeight.w600)),
                const Spacer(),
                Text('Today ${fmtInt(controller.todaySteps)}', style: bodyStyle(13, color: AppColors.accent, weight: FontWeight.w700)),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

/// Full activity history page: chart, lifetime totals and demo-walk controls.
class ActivityScreen extends StatelessWidget {
  final AppController controller;
  const ActivityScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Activity', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final days = buildLastDays(controller.dailySteps);
          final total = days.fold<int>(0, (a, d) => a + d.steps);
          final avg = days.isEmpty ? 0 : total ~/ days.length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              const SectionHeader(title: 'Last 14 days', subtitle: 'Daily steps from your step sensor'),
              const SizedBox(height: 12),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                child: Column(children: [
                  ActivityBarChart(days: days),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text('Average ${fmtInt(avg)} steps / day', style: bodyStyle(13, weight: FontWeight.w600)),
                    const Spacer(),
                    Text('Today ${fmtInt(controller.todaySteps)}', style: bodyStyle(13, color: AppColors.accent, weight: FontWeight.w700)),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  _stat('Today', '${fmtKm(controller.todayKm)} km'),
                  _stat('Lifetime', '${fmtKm(controller.lifetimeKm)} km'),
                  _stat('Lifetime steps', fmtInt(controller.lifetimeSteps)),
                ]),
              ),
              if (!controller.pedometerAvailable) ...[
                const SizedBox(height: 16),
                Container(
                  decoration: cardDecoration(radius: 20),
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('Simulate a walk', style: bodyStyle(15, weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('No step sensor on this device — add steps to see your expedition progress move.',
                        style: bodyStyle(13, color: AppColors.muted, height: 1.5)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(1000), child: const Text('+1,000'))),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(5000), child: const Text('+5,000'))),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(15000), child: const Text('+15,000'))),
                    ]),
                  ]),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(children: [
        Text(value, style: numStyle(16)),
        const SizedBox(height: 3),
        Text(label, style: bodyStyle(11.5, color: AppColors.muted)),
      ]),
    );
  }
}
