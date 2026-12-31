import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/features/social/widgets/club_card.dart';
import 'package:summora/features/social/widgets/create_club_sheet.dart';
import 'package:summora/features/social/widgets/join_club_sheet.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// "Your Clubs" block used inside the Profile tab.
class ClubsSection extends StatelessWidget {
  final AppController controller;
  const ClubsSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final myClubs = SocialRepository.myClubs(controller);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionHeader(title: 'Your Clubs', subtitle: 'Teams you lead or belong to'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => showCreateClubSheet(context, controller),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Create Club'),
            style: _btnStyle(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => showJoinClubSheet(context, controller),
            icon: const Icon(Icons.lock_outline, size: 18),
            label: const Text('Join by Code'),
            style: _btnStyle(),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      if (myClubs.isEmpty)
        Container(
          decoration: cardDecoration(radius: 20),
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            const Icon(Icons.groups_outlined, color: AppColors.pine, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text('No clubs yet — create one and share its secret code, or join a friend\'s club.',
                style: bodyStyle(13.5, color: AppColors.muted, height: 1.45))),
          ]),
        )
      else
        for (final club in myClubs) ...[
          ClubCard(
            club: club,
            controller: controller,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: club.id, controller: controller))),
          ),
          const SizedBox(height: 12),
        ],
    ]);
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
