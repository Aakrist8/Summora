import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/features/social/screens/person_postcard_screen.dart';
import 'package:summora/features/social/widgets/leaderboard_section.dart';

class LeaderboardScreen extends StatefulWidget {
  final AppController controller;
  const LeaderboardScreen({super.key, required this.controller});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _showsClubs = false;
  AppController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Leaderboard', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Text('Total lifetime steps', style: displayStyle(22)),
              const SizedBox(height: 4),
              Text('Individuals and clubs compete on the same mountain.', style: bodyStyle(13.5, color: AppColors.muted)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.pineSoft, borderRadius: BorderRadius.circular(999)),
                child: Row(children: [
                  _segment('Individuals', !_showsClubs, () => setState(() => _showsClubs = false)),
                  _segment('Clubs', _showsClubs, () => setState(() => _showsClubs = true)),
                ]),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                child: _showsClubs
                    ? Column(children: [
                        for (final (i, club) in SocialRepository.leaderboardClubs(controller).indexed)
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: club.id, controller: controller))),
                            child: LeaderboardClubRow(rank: i + 1, club: club, controller: controller),
                          ),
                      ])
                    : Column(children: [
                        for (final (i, person) in SocialRepository.leaderboardIndividuals(controller).indexed)
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PersonPostcardScreen(personId: person.id, controller: controller, onGoTab: (_) {}),
                              ),
                            ),
                            child: LeaderboardPersonRow(rank: i + 1, person: person),
                          ),
                      ]),
              ),
              const SizedBox(height: 14),
              Text('Tap a trekker or a club to open their page. Your rank updates live as you walk.',
                  textAlign: TextAlign.center, style: bodyStyle(12.5, color: AppColors.muted, height: 1.5)),
            ],
          );
        },
      ),
    );
  }

  Widget _segment(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(color: selected ? AppColors.pine : Colors.transparent, borderRadius: BorderRadius.circular(999)),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.pine)),
        ),
      ),
    );
  }
}
