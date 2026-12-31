import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/history/screens/history_screen.dart';
import 'package:summora/features/profile/screens/customize_postcard_screen.dart';
import 'package:summora/features/profile/screens/edit_profile_screen.dart';
import 'package:summora/features/profile/screens/settings_screen.dart';
import 'package:summora/features/profile/widgets/clubs_section.dart';
import 'package:summora/features/profile/widgets/profile_header.dart';
import 'package:summora/features/profile/widgets/stats_banner.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/person_postcard_screen.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Profile tab (bottom navigation): photo + details, postcard preview and
/// customisation, clubs, history (activity + expeditions + achievements),
/// settings and reset.
class ProfileScreen extends StatelessWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const ProfileScreen({super.key, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final me = SocialRepository.me(controller);
        final myClubs = SocialRepository.myClubs(controller);
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text('Profile', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              ProfileHeader(
                controller: controller,
                onEditProfile: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(controller: controller))),
              ),
              const SizedBox(height: 20),
              StatsBanner(controller: controller),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(controller: controller))),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit Profile'),
                    style: _btnStyle(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomizePostcardScreen(controller: controller))),
                    icon: const Icon(Icons.style_outlined, size: 18),
                    label: const Text('Customize Postcard'),
                    style: _btnStyle(),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              const SectionHeader(title: 'My Postcard', subtitle: 'This is how trekkers see you in Social — tap to open'),
              const SizedBox(height: 12),
              PersonPostcardCard(
                person: me,
                compact: true,
                clubName: myClubs.isEmpty ? null : myClubs.first.name,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PersonPostcardScreen(personId: 'you', controller: controller, onGoTab: onGoTab)),
                ),
              ),
              const SizedBox(height: 24),
              ClubsSection(controller: controller),
              const SizedBox(height: 24),
              HistorySections(controller: controller, onGoTab: onGoTab),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(controller: controller))),
                child: Container(
                  decoration: cardDecoration(radius: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(children: [
                    const Icon(Icons.settings_outlined, color: AppColors.pine, size: 21),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Settings', style: bodyStyle(14.5, weight: FontWeight.w600)),
                      Text('Daily goal, stride length, step sensor', style: bodyStyle(12, color: AppColors.muted)),
                    ])),
                    const Icon(Icons.chevron_right, color: AppColors.stone),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: Text('Reset all data?', style: displayStyle(19)),
                      content: Text('This deletes your expeditions, activity history, achievements, clubs and postcard — and starts SummitTrail fresh.',
                          style: bodyStyle(14, color: AppColors.muted, height: 1.5)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Reset')),
                      ],
                    ),
                  );
                  if (ok == true) await controller.resetAll();
                },
                child: Text('Reset all data', style: GoogleFonts.inter(color: const Color(0xFFB0413E), fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ],
          ),
        );
      },
    );
  }

  ButtonStyle _btnStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.pine,
      side: const BorderSide(color: AppColors.pine),
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      textStyle: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700),
    );
  }
}
