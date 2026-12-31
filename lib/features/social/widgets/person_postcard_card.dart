import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/features/achievements/models/achievement_data.dart';
import 'package:summora/features/social/models/social_models.dart';

class PostcardThemes {
  static const Map<String, List<Color>> gradients = {
    'pine': [Color(0xFF1E3F35), Color(0xFF2E5A4C)],
    'terracotta': [Color(0xFFD96B43), Color(0xFFB0542F)],
    'slate': [Color(0xFF334155), Color(0xFF64748B)],
    'sunset': [Color(0xFF9A3B26), Color(0xFFE8A87C)],
  };
  static const List<String> ids = ['pine', 'terracotta', 'slate', 'sunset'];
  static List<Color> forId(String id) => gradients[id] ?? gradients['pine']!;
}

/// A person's public postcard: cover photo with their quote, avatar, name,
/// location, optional stats and achievement badges (per their customisation).
class PersonPostcardCard extends StatelessWidget {
  final PersonProfile person;
  final bool compact;
  final String? clubName;
  final VoidCallback? onTap;
  const PersonPostcardCard({super.key, required this.person, this.compact = false, this.clubName, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = person;
    final theme = PostcardThemes.forId(p.postcard.themeId);
    final coverH = compact ? 84.0 : 132.0;
    final avatarSize = compact ? 54.0 : 68.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(radius: 24),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                height: coverH,
                width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  NetworkPhoto(url: p.postcard.coverUrl, width: double.infinity, height: coverH),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [theme[0].withValues(alpha: 0.45), theme[1].withValues(alpha: 0.12)],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                  ),
                  if (p.postcard.quote.trim().isNotEmpty)
                    Positioned(
                      left: 16 + avatarSize + 12,
                      right: 16,
                      bottom: 12,
                      child: Text('“${p.postcard.quote}”',
                          style: GoogleFonts.inter(fontSize: compact ? 12 : 13.5, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                ]),
              ),
              Positioned(
                left: 16,
                bottom: -avatarSize / 2,
                child: _avatar(p, avatarSize),
              ),
            ],
          ),
          SizedBox(height: avatarSize / 2 + 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(p.name, style: displayStyle(compact ? 18 : 21), overflow: TextOverflow.ellipsis),
                ),
                if (p.isYou) ...[
                  const Pill(text: 'You', bg: AppColors.pine, fg: Colors.white),
                  const SizedBox(width: 6),
                ],
                if (clubName != null)
                  Pill(text: clubName!, bg: AppColors.pineSoft, fg: AppColors.pine, icon: Icons.group_outlined),
              ]),
              const SizedBox(height: 3),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
                const SizedBox(width: 4),
                Text(p.location, style: bodyStyle(12.5, color: AppColors.muted)),
              ]),
              if (!compact && p.bio.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(p.bio, style: bodyStyle(13, color: const Color(0xFF35423B), height: 1.45)),
              ],
              if (p.postcard.showStats) ...[
                const SizedBox(height: 12),
                if (compact)
                  Text('${fmtKm(p.totalKm)} km walked • ${p.expeditionsCompleted} expeditions • ${p.checkpointsUnlocked} checkpoints',
                      style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.pineDark)),
                if (!compact)
                  Row(children: [
                    _stat('${fmtKm(p.totalKm)} km', 'Walked'),
                    _stat('${p.expeditionsCompleted}', 'Expeditions'),
                    _stat('${p.checkpointsUnlocked}', 'Checkpoints'),
                    _stat(fmtInt(p.totalSteps), 'Total steps'),
                  ]),
              ],
              if (p.postcard.showAchievements && p.achievementIds.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(children: [
                  for (final id in p.achievementIds.take(5))
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: AppColors.pine, shape: BoxShape.circle),
                      child: Icon(achievementById(id).icon, size: 13, color: Colors.white),
                    ),
                  if (p.achievementIds.length > 5)
                    Text('+${p.achievementIds.length - 5} badges', style: bodyStyle(11.5, color: AppColors.muted, weight: FontWeight.w600)),
                ]),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: numStyle(14.5)),
        Text(label, style: bodyStyle(11, color: AppColors.muted)),
      ]),
    );
  }

  static Widget avatarFor(PersonProfile p, double size) => _avatar(p, size);

  static Widget _avatar(PersonProfile p, double size) {
    final path = p.photoPath;
    final hasPhoto = path != null && path.isNotEmpty && File(path).existsSync();
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: Color(p.avatarColor),
        backgroundImage: hasPhoto ? FileImage(File(path)) : null,
        child: hasPhoto
            ? null
            : Text(p.initials, style: GoogleFonts.inter(fontSize: size * 0.36, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}
