import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/models/club_model.dart';
import 'package:summora/features/social/repositories/social_repository.dart';

class ClubCard extends StatelessWidget {
  final Club club;
  final AppController controller;
  final VoidCallback? onTap;
  const ClubCard({super.key, required this.club, required this.controller, this.onTap});

  @override
  Widget build(BuildContext context) {
    final stats = SocialRepository.clubStats(club, controller);
    final leader = SocialRepository.personById(club.leaderId, controller);
    final isMine = SocialRepository.isMyClub(club, controller);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(radius: 20),
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(color: AppColors.pineSoft, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.groups_outlined, color: AppColors.pine, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(club.name, style: bodyStyle(15.5, weight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                if (isMine) ...[
                  const Pill(text: 'My club', bg: AppColors.accentSoft, fg: AppColors.accent),
                  const SizedBox(width: 6),
                ],
                Pill(text: club.code, bg: AppColors.bg, fg: AppColors.pine, icon: Icons.lock_outline),
              ]),
              const SizedBox(height: 4),
              Text('${stats.memberCount} members • ${fmtKm(stats.totalKm)} km • ${fmtInt(stats.totalSteps)} steps',
                  style: bodyStyle(12.5, color: AppColors.muted)),
              if (leader != null)
                Text('Leader: ${leader.name}${leader.isYou ? ' (you)' : ''}', style: bodyStyle(12, color: AppColors.muted)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.stone),
        ]),
      ),
    );
  }
}
