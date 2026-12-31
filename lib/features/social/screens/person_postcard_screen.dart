import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/features/profile/screens/customize_postcard_screen.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/features/social/widgets/club_card.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/core/services/share_postcard_service.dart';
import 'package:summora/shared/widgets/primary_button.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Full postcard page for one person. Your own postcard reflects your
/// Profile customisations live; other people's postcards are view-only.
class PersonPostcardScreen extends StatelessWidget {
  final String personId;
  final AppController controller;
  final void Function(int tab) onGoTab;
  const PersonPostcardScreen({super.key, required this.personId, required this.controller, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final person = SocialRepository.personById(personId, controller);
        if (person == null) {
          return Scaffold(
            appBar: AppBar(title: Text('Postcard', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700))),
            body: const Center(child: Text('This trekker could not be found.')),
          );
        }
        final club = person.clubId == null ? null : SocialRepository.clubById(person.clubId!, controller);
        final isMine = person.isYou;
        final boundaryKey = GlobalKey();
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            title: Text(isMine ? 'My Postcard' : 'Postcard', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              RepaintBoundary(key: boundaryKey, child: PersonPostcardCard(person: person, clubName: club?.name)),
              const SizedBox(height: 16),
              if (isMine)
                PrimaryButton(
                  text: 'Customize My Postcard',
                  icon: Icons.edit_outlined,
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CustomizePostcardScreen(controller: controller))),
                )
              else ...[
                PrimaryButton(
                  text: controller.isFollowing(person.id) ? 'Following' : 'Follow',
                  icon: controller.isFollowing(person.id) ? Icons.check : Icons.person_add_outlined,
                  onPressed: () => controller.toggleFollowPerson(person.id),
                ),
                const SizedBox(height: 8),
                Center(child: Text('Demo trekker in Phase 1 — real people arrive with accounts in a later phase.',
                    textAlign: TextAlign.center, style: bodyStyle(11.5, color: AppColors.muted))),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await SharePostcardService.shareBoundary(
                    boundaryKey,
                    text: '${person.name} • ${person.location} — via SummitTrail',
                    fileName: 'summitrail_postcard_${person.id}.png',
                  );
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not render the postcard image')));
                  }
                },
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Share Postcard'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.pine,
                  side: const BorderSide(color: AppColors.pine),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Details'),
              const SizedBox(height: 10),
              Container(
                decoration: cardDecoration(radius: 20),
                child: Column(children: [
                  _detailRow(Icons.location_on_outlined, 'Location', person.location),
                  _divider(),
                  _detailRow(Icons.calendar_month_outlined, 'Member since', person.memberSinceLabel),
                  if (isMine && person.email != null) ...[
                    _divider(),
                    _detailRow(Icons.email_outlined, 'Email', person.email!),
                  ],
                  if (club != null) ...[
                    _divider(),
                    _detailRow(Icons.groups_outlined, 'Club', club.name),
                  ],
                ]),
              ),
              if (person.postcard.showAchievements && person.achievementIds.isNotEmpty) ...[
                const SizedBox(height: 20),
                const SectionHeader(title: 'Achievements'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  children: [
                    for (final id in person.achievementIds)
                      SizedBox(
                        width: 76,
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(color: AppColors.pine, shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 1.5)),
                            child: Icon(achievementById(id).icon, size: 20, color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(achievementById(id).title, textAlign: TextAlign.center, style: bodyStyle(11, weight: FontWeight.w600, height: 1.25)),
                        ]),
                      ),
                  ],
                ),
              ],
              if (club != null) ...[
                const SizedBox(height: 20),
                const SectionHeader(title: 'Club'),
                const SizedBox(height: 12),
                ClubCard(
                  club: club,
                  controller: controller,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: club.id, controller: controller))),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 18, endIndent: 18, color: AppColors.border);

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(children: [
        Icon(icon, color: AppColors.pine, size: 19),
        const SizedBox(width: 12),
        Text(label, style: bodyStyle(13.5, color: AppColors.muted)),
        const Spacer(),
        Flexible(child: Text(value, textAlign: TextAlign.right, style: bodyStyle(13.5, weight: FontWeight.w600))),
      ]),
    );
  }
}
