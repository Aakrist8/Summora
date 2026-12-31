import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/providers/social_provider.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/features/social/screens/leaderboard_screen.dart';
import 'package:summora/features/social/screens/person_postcard_screen.dart';
import 'package:summora/features/social/widgets/club_card.dart';
import 'package:summora/features/social/widgets/create_club_sheet.dart';
import 'package:summora/features/social/widgets/join_club_sheet.dart';
import 'package:summora/features/social/widgets/leaderboard_section.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Social tab (main screen): search trekkers to see their postcard,
/// your clubs (create/join by secret code), and the leaderboard.
class SocialScreen extends StatefulWidget {
  final AppController controller;
  final void Function(int tab) onGoTab;
  const SocialScreen({super.key, required this.controller, required this.onGoTab});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> {
  final _provider = SocialProvider();
  AppController get controller => widget.controller;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _openPerson(String personId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PersonPostcardScreen(personId: personId, controller: controller, onGoTab: widget.onGoTab)),
    );
  }

  void _openClub(String clubId) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: clubId, controller: controller)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, _provider]),
      builder: (context, _) {
        final results = SocialRepository.searchPeople(_provider.query, controller);
        final myClubs = SocialRepository.myClubs(controller);
        final searching = _provider.query.trim().isNotEmpty;
        return TopoBackground(
          seed: 9,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Text('Social', style: displayStyle(30)),
              const SizedBox(height: 4),
              Text('Find trekkers, share postcards, and climb club leaderboards together.',
                  style: bodyStyle(14.5, color: AppColors.muted, height: 1.45)),
              const SizedBox(height: 16),
              TextField(
                controller: _provider.searchController,
                onChanged: _provider.setQuery,
                style: bodyStyle(15),
                decoration: InputDecoration(
                  hintText: 'Search a person by name or place…',
                  hintStyle: bodyStyle(15, color: AppColors.muted),
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AppColors.pine)),
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: searching ? 'Results' : 'Suggested trekkers',
                subtitle: searching ? '${results.length} found — tap a postcard to view it' : 'Tap a postcard to view that trekker',
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                Container(
                  decoration: cardDecoration(radius: 20),
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    const Icon(Icons.person_search_outlined, size: 36, color: AppColors.stone),
                    const SizedBox(height: 10),
                    Text('No trekkers match “${_provider.query}”', style: bodyStyle(15, weight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Try a name like Tenzin, Priya or your own name.', style: bodyStyle(13, color: AppColors.muted)),
                  ]),
                )
              else
                for (final person in results) ...[
                  PersonPostcardCard(
                    person: person,
                    compact: true,
                    clubName: person.clubId == null ? null : SocialRepository.clubById(person.clubId!, controller)?.name,
                    onTap: () => _openPerson(person.id),
                  ),
                  const SizedBox(height: 14),
                ],
              const SizedBox(height: 10),
              const SectionHeader(title: 'Your Clubs', subtitle: 'Create one, or join with a secret code'),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showCreateClubSheet(context, controller),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Create Club'),
                    style: _outlineStyle(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showJoinClubSheet(context, controller),
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: const Text('Join by Code'),
                    style: _outlineStyle(),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              if (myClubs.isEmpty)
                Container(
                  decoration: cardDecoration(radius: 20),
                  padding: const EdgeInsets.all(18),
                  child: Row(children: [
                    const Icon(Icons.groups_outlined, color: AppColors.pine, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text('No clubs yet. Create one and invite friends — you will be the leader.',
                        style: bodyStyle(13.5, color: AppColors.muted, height: 1.45))),
                  ]),
                )
              else
                for (final club in myClubs) ...[
                  ClubCard(club: club, controller: controller, onTap: () => _openClub(club.id)),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 14),
              LeaderboardSection(
                controller: controller,
                showsClubs: _provider.leaderboardShowsClubs,
                onShowsClubsChanged: _provider.setLeaderboardShowsClubs,
                onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen(controller: controller))),
              ),
            ],
          ),
        );
      },
    );
  }

  ButtonStyle _outlineStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.pine,
      side: const BorderSide(color: AppColors.pine),
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      textStyle: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700),
    );
  }
}
