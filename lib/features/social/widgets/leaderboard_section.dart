import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/models/club_model.dart';
import 'package:summora/features/social/models/social_models.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/section_header.dart';

class LeaderboardSection extends StatelessWidget {
  final AppController controller;
  final bool showsClubs;
  final ValueChanged<bool> onShowsClubsChanged;
  final VoidCallback? onSeeAll;
  const LeaderboardSection({
    super.key,
    required this.controller,
    required this.showsClubs,
    required this.onShowsClubsChanged,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader(
        title: 'Leaderboard',
        subtitle: 'Who is walking the most?',
        trailing: onSeeAll == null
            ? null
            : TextButton(
                onPressed: onSeeAll,
                child: Text('See all', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.accent)),
              ),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.pineSoft, borderRadius: BorderRadius.circular(999)),
        child: Row(children: [
          _segment('Individuals', !showsClubs, () => onShowsClubsChanged(false)),
          _segment('Clubs', showsClubs, () => onShowsClubsChanged(true)),
        ]),
      ),
      const SizedBox(height: 12),
      Container(
        decoration: cardDecoration(radius: 20),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        child: showsClubs
            ? Column(children: [
                for (final (i, club) in SocialRepository.leaderboardClubs(controller).take(5).indexed)
                  LeaderboardClubRow(rank: i + 1, club: club, controller: controller),
              ])
            : Column(children: [
                for (final (i, person) in SocialRepository.leaderboardIndividuals(controller).take(5).indexed)
                  LeaderboardPersonRow(rank: i + 1, person: person),
              ]),
      ),
    ]);
  }

  Widget _segment(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.pine : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.pine)),
        ),
      ),
    );
  }
}

Widget rankBadge(int rank) {
  final bg = rank == 1 ? AppColors.accent : (rank <= 3 ? AppColors.pineSoft : Colors.transparent);
  final fg = rank == 1 ? Colors.white : AppColors.pine;
  return Container(
    width: 30,
    height: 30,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
    child: Text('$rank', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: fg)),
  );
}

class LeaderboardPersonRow extends StatelessWidget {
  final int rank;
  final PersonProfile person;
  const LeaderboardPersonRow({super.key, required this.rank, required this.person});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        rankBadge(rank),
        const SizedBox(width: 10),
        PersonPostcardCard.avatarFor(person, 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text(person.name, style: bodyStyle(14, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              if (person.isYou) ...[
                const SizedBox(width: 6),
                const Pill(text: 'You', bg: AppColors.pine, fg: Colors.white),
              ],
            ]),
            Text(person.location, style: bodyStyle(11.5, color: AppColors.muted)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(fmtInt(person.totalSteps), style: numStyle(14)),
          Text('steps', style: bodyStyle(10.5, color: AppColors.muted)),
        ]),
      ]),
    );
  }
}

class LeaderboardClubRow extends StatelessWidget {
  final int rank;
  final Club club;
  final AppController controller;
  const LeaderboardClubRow({super.key, required this.rank, required this.club, required this.controller});

  @override
  Widget build(BuildContext context) {
    final stats = SocialRepository.clubStats(club, controller);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        rankBadge(rank),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.pineSoft, shape: BoxShape.circle),
          child: const Icon(Icons.groups_outlined, size: 17, color: AppColors.pine),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(club.name, style: bodyStyle(14, weight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            Text('${stats.memberCount} members', style: bodyStyle(11.5, color: AppColors.muted)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(fmtInt(stats.totalSteps), style: numStyle(14)),
          Text('steps', style: bodyStyle(10.5, color: AppColors.muted)),
        ]),
      ]),
    );
  }
}
