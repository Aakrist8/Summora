import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/shared/widgets/section_header.dart';
import 'package:summora/features/activity/services/background_step_sync.dart';
import 'package:summora/features/activity/services/notification_service.dart';

class SettingsBody extends StatelessWidget {
  final AppController controller;
  const SettingsBody({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionHeader(title: 'Settings'),
              const SizedBox(height: 12),
              Container(
                decoration: cardDecoration(radius: 20),
                child: Column(children: [
                  _settingRow(
                    icon: Icons.flag_outlined,
                    title: 'Daily step goal',
                    trailing: _stepper(
                      valueLabel: fmtInt(controller.dailyGoal),
                      onMinus: () => controller.setDailyGoal(controller.dailyGoal - 500),
                      onPlus: () => controller.setDailyGoal(controller.dailyGoal + 500),
                    ),
                  ),
                  _divider(),
                  _settingRow(
                    icon: Icons.directions_walk,
                    title: 'Stride length',
                    subtitle: 'Used to convert steps into kilometres',
                    trailing: _stepper(
                      valueLabel: '${controller.strideCm.round()} cm',
                      onMinus: () => controller.setStrideCm(controller.strideCm - 5),
                      onPlus: () => controller.setStrideCm(controller.strideCm + 5),
                    ),
                  ),
                  _divider(),
                  _settingRow(
                    icon: Icons.sensor_occupied_outlined,
                    title: 'Step sensor',
                    subtitle: controller.pedometerAvailable ? 'Connected — counting your steps live' : (controller.pedometerStatus ?? 'Connecting…'),
                    trailing: Icon(controller.pedometerAvailable ? Icons.check_circle : Icons.error_outline,
                        color: controller.pedometerAvailable ? AppColors.pine : AppColors.accent, size: 20),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Testing & demo', style: bodyStyle(15, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('No step sensor on this device? Simulate a walk to see checkpoints and achievements unlock. On a real phone, steps are counted automatically.',
                      style: bodyStyle(13, color: AppColors.muted, height: 1.5)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(1000), child: const Text('+1,000 steps'))),
                    const SizedBox(width: 10),
                    Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(5000), child: const Text('+5,000 steps'))),
                    const SizedBox(width: 10),
                    Expanded(child: OutlinedButton(onPressed: () => controller.simulateSteps(15000), child: const Text('+15,000 steps'))),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Background step sync', style: bodyStyle(15, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Checks the step counter every 15 minutes in the background, so walking counts even when SummitTrail is closed. Claimed steps sync into your expedition when you next open the app.',
                      style: bodyStyle(13, color: AppColors.muted, height: 1.5)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.backgroundSyncEnabled,
                    activeThumbColor: AppColors.pine,
                    title: Text('Background sync', style: bodyStyle(14.5, weight: FontWeight.w600)),
                    onChanged: (v) async {
                      controller.setBackgroundSyncEnabled(v);
                      try {
                        if (v) {
                          await BackgroundStepSync.register();
                        } else {
                          await BackgroundStepSync.unregister();
                        }
                      } catch (_) {}
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.bgStatus == null
                        ? 'No background sync yet — tap Sync now.'
                        : 'Status: ${controller.bgStatus == 'ok' ? 'Sensor OK' : 'Sensor unavailable on this device'}${controller.bgLastSyncAt != null ? ' • Last sync ${fmtDate(controller.bgLastSyncAt!)} ${controller.bgLastSyncAt!.hour.toString().padLeft(2, '0')}:${controller.bgLastSyncAt!.minute.toString().padLeft(2, '0')}' : ''}',
                    style: bodyStyle(12.5, color: AppColors.muted, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      await controller.syncBackgroundNowAndMerge();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(controller.bgStatus == 'ok' ? 'Background sync complete' : 'Sync ran — no step sensor on this device')));
                      }
                    },
                    child: const Text('Sync now'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Notifications', style: bodyStyle(15, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Checkpoint postcards and completions arrive as notifications. Daily reminder at 8:00 PM helps you keep moving.',
                      style: bodyStyle(13, color: AppColors.muted, height: 1.5)),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.notificationsEnabled,
                    activeThumbColor: AppColors.pine,
                    title: Text('Milestone notifications', style: bodyStyle(14.5, weight: FontWeight.w600)),
                    onChanged: (v) async {
                      controller.setNotificationsEnabled(v);
                      if (v) {
                        try {
                          await NotificationService.requestPermissions();
                        } catch (_) {}
                      }
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.dailyReminderEnabled,
                    activeThumbColor: AppColors.pine,
                    title: Text('Daily reminder (8:00 PM)', style: bodyStyle(14.5, weight: FontWeight.w600)),
                    onChanged: (v) async {
                      controller.setDailyReminderEnabled(v);
                      try {
                        if (v) {
                          await NotificationService.requestPermissions();
                          await NotificationService.scheduleDailyReminder();
                        } else {
                          await NotificationService.cancelDailyReminder();
                        }
                      } catch (_) {}
                    },
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.all(18),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline, color: AppColors.pine, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'SummitTrail journeys are virtual: your real-world steps move you along famous routes, but you are not claiming to have visited the actual locations.',
                      style: bodyStyle(13, color: AppColors.muted, height: 1.55),
                    ),
                  ),
                ]),
              ),
    ]);
  }

  Widget _divider() => const Divider(height: 1, indent: 18, endIndent: 18, color: AppColors.border);

  Widget _stepper({required String valueLabel, required VoidCallback onMinus, required VoidCallback onPlus}) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _roundBtn(Icons.remove, onMinus),
      SizedBox(width: 64, child: Text(valueLabel, textAlign: TextAlign.center, style: numStyle(14))),
      _roundBtn(Icons.add, onPlus),
    ]);
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: AppColors.pineSoft, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: AppColors.pine),
      ),
    );
  }

  Widget _settingRow({required IconData icon, required String title, String? subtitle, required Widget trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      child: Row(children: [
        Icon(icon, color: AppColors.pine, size: 21),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: bodyStyle(14.5, weight: FontWeight.w600)),
            if (subtitle != null) Text(subtitle, style: bodyStyle(12, color: AppColors.muted, height: 1.35)),
          ]),
        ),
        trailing,
      ]),
    );
  }

}

class SettingsScreen extends StatelessWidget {
  final AppController controller;
  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text('Settings', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)), centerTitle: true),
      body: AnimatedBuilder(animation: controller, builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [SettingsBody(controller: controller)],
      )),
    );
  }
}
