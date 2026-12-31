import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/models/club_model.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Club page: secret code (copyable), combined score, members, club
/// achievements — and, for leaders of their own club, kick controls.
class ClubDetailScreen extends StatelessWidget {
  final String clubId;
  final AppController controller;
  const ClubDetailScreen({super.key, required this.clubId, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final club = SocialRepository.clubById(clubId, controller);
        if (club == null) {
          return Scaffold(
            appBar: AppBar(title: Text('Club', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700))),
            body: const Center(child: Text('This club no longer exists.')),
          );
        }
        final stats = SocialRepository.clubStats(club, controller);
        final members = SocialRepository.clubMembers(club, controller);
        final iAmLeader = club.isLeader('you');
        final iAmMember = club.isMember('you');
        final badges = _clubBadges(club, stats);

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            title: Text('Club', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              // Header
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.pine, Color(0xFF2E5A4C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.groups_outlined, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Text(club.name, style: GoogleFonts.fraunces(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white))),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Text('Secret code:', style: bodyStyle(13, color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(width: 8),
                    Text(club.code,
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: club.code));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Club code copied')));
                        }
                      },
                      icon: const Icon(Icons.copy, size: 16, color: Colors.white),
                    ),
                  ]),
                  Text('Share this code so others can join ${club.name}.', style: bodyStyle(12, color: Colors.white.withValues(alpha: 0.7))),
                ]),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(children: [
                  _stat('${stats.memberCount}', 'Members'),
                  _vDiv(),
                  _stat(fmtInt(stats.totalSteps), 'Total steps'),
                  _vDiv(),
                  _stat('${fmtKm(stats.totalKm)} km', 'Together'),
                ]),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Club Achievements', subtitle: 'Earned together, member by member'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 14,
                children: [
                  for (final b in badges)
                    SizedBox(
                      width: 76,
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: b.unlocked ? AppColors.pine : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: b.unlocked ? AppColors.accent : AppColors.border, width: 1.5),
                          ),
                          child: Icon(b.icon, size: 20, color: b.unlocked ? Colors.white : AppColors.stone),
                        ),
                        const SizedBox(height: 6),
                        Text(b.label, textAlign: TextAlign.center, style: bodyStyle(11, weight: FontWeight.w600, color: b.unlocked ? AppColors.pineDark : AppColors.muted, height: 1.25)),
                      ]),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              SectionHeader(
                title: 'Members',
                subtitle: iAmLeader ? 'You are the leader — you can remove members' : 'Ranked by distance walked',
                trailing: Pill(text: '${members.length}', bg: AppColors.pineSoft, fg: AppColors.pine),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: cardDecoration(radius: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(children: [
                  for (int i = 0; i < members.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: AppColors.border),
                    _memberRow(context, club, members[i], iAmLeader),
                  ],
                ]),
              ),
              const SizedBox(height: 20),
              if (!iAmMember)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (club.isUserClub) {
                        controller.joinUserClub(club.id);
                      } else {
                        controller.joinSampleClub(club.id);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Welcome to ${club.name}')));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.pine,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      elevation: 0,
                    ),
                    child: const Text('Join Club'),
                  ),
                )
              else if (iAmLeader)
                TextButton(
                  onPressed: () => _confirmLeave(context, club, deleteClub: true),
                  child: Text('Delete club', style: GoogleFonts.inter(color: const Color(0xFFB0413E), fontWeight: FontWeight.w600)),
                )
              else
                TextButton(
                  onPressed: () => _confirmLeave(context, club, deleteClub: false),
                  child: Text('Leave club', style: GoogleFonts.inter(color: const Color(0xFFB0413E), fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _vDiv() => Container(width: 1, height: 34, color: AppColors.border);

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(children: [
        Text(value, style: numStyle(16)),
        const SizedBox(height: 2),
        Text(label, style: bodyStyle(11.5, color: AppColors.muted)),
      ]),
    );
  }

  Widget _memberRow(BuildContext context, Club club, person, bool iAmLeader) {
    final isLeader = club.isLeader(person.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        PersonPostcardCard.avatarFor(person, 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text(person.name, style: bodyStyle(14.5, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              if (person.isYou) ...[
                const SizedBox(width: 6),
                const Pill(text: 'You', bg: AppColors.pine, fg: Colors.white),
              ],
              if (isLeader) ...[
                const SizedBox(width: 6),
                const Pill(text: 'Leader', bg: AppColors.accentSoft, fg: AppColors.accent, icon: Icons.star_outline),
              ],
            ]),
            Text('${fmtKm(person.totalKm)} km • ${fmtInt(person.totalSteps)} steps', style: bodyStyle(12, color: AppColors.muted)),
          ]),
        ),
        if (iAmLeader && !person.isYou)
          IconButton(
            tooltip: 'Kick ${person.name}',
            onPressed: () => _confirmKick(context, club, person.id, person.name),
            icon: const Icon(Icons.person_remove_outlined, color: Color(0xFFB0413E), size: 20),
          ),
      ]),
    );
  }

  Future<void> _confirmKick(BuildContext context, Club club, String personId, String personName) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text('Kick $personName?', style: displayStyle(19)),
        content: Text('They will be removed from ${club.name}. They can rejoin later with the secret code.', style: bodyStyle(14, color: AppColors.muted, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Kick')),
        ],
      ),
    );
    if (ok == true) controller.kickMember(club.id, personId);
  }

  Future<void> _confirmLeave(BuildContext context, Club club, {required bool deleteClub}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(deleteClub ? 'Delete ${club.name}?' : 'Leave ${club.name}?', style: displayStyle(19)),
        content: Text(
          deleteClub ? 'As the leader you can delete this club. All members will lose access.' : 'You can rejoin later with the secret code.',
          style: bodyStyle(14, color: AppColors.muted, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dCtx, true), child: Text(deleteClub ? 'Delete' : 'Leave')),
        ],
      ),
    );
    if (ok == true) {
      controller.leaveClub(club.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  List<({IconData icon, String label, bool unlocked})> _clubBadges(Club club, ClubStats stats) {
    return [
      (icon: Icons.flag_outlined, label: 'First 100 km', unlocked: stats.totalKm >= 100),
      (icon: Icons.route_outlined, label: '500 km Together', unlocked: stats.totalKm >= 500),
      (icon: Icons.terrain_outlined, label: '1000 km Together', unlocked: stats.totalKm >= 1000),
      (icon: Icons.group_outlined, label: '5 Members', unlocked: stats.memberCount >= 5),
      (icon: Icons.groups_outlined, label: '10 Members', unlocked: stats.memberCount >= 10),
    ];
  }
}
