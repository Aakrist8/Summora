import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/data/repositories/expedition_repository.dart';
import 'package:summora/features/social/models/social_models.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/primary_button.dart';
import 'package:summora/shared/widgets/section_header.dart';

/// Customize your public postcard (the card trekkers see in Social):
/// theme gradient, quote, cover photo, and what to show.
class CustomizePostcardScreen extends StatefulWidget {
  final AppController controller;
  const CustomizePostcardScreen({super.key, required this.controller});

  @override
  State<CustomizePostcardScreen> createState() => _CustomizePostcardScreenState();
}

class _CustomizePostcardScreenState extends State<CustomizePostcardScreen> {
  late String _themeId;
  late final TextEditingController _quote;
  late String _coverUrl;
  late bool _showStats;
  late bool _showAchievements;

  AppController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _themeId = controller.postcardThemeId;
    _quote = TextEditingController(text: controller.postcardQuote);
    _coverUrl = controller.postcardCoverUrl.isEmpty ? expeditionById('ebc').coverUrl : controller.postcardCoverUrl;
    _showStats = controller.postcardShowStats;
    _showAchievements = controller.postcardShowAchievements;
    _quote.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _quote.dispose();
    super.dispose();
  }

  PersonProfile _draft() {
    final me = SocialRepository.me(controller);
    return PersonProfile(
      id: me.id,
      name: me.name,
      location: me.location,
      bio: me.bio,
      email: me.email,
      photoPath: me.photoPath,
      avatarColor: me.avatarColor,
      totalSteps: me.totalSteps,
      totalKm: me.totalKm,
      expeditionsCompleted: me.expeditionsCompleted,
      checkpointsUnlocked: me.checkpointsUnlocked,
      clubId: me.clubId,
      achievementIds: me.achievementIds,
      postcard: PostcardConfig(
        themeId: _themeId,
        quote: _quote.text,
        coverUrl: _coverUrl,
        showStats: _showStats,
        showAchievements: _showAchievements,
      ),
      memberSinceLabel: me.memberSinceLabel,
    );
  }

  void _save() {
    controller.setPostcardConfig(
      themeId: _themeId,
      quote: _quote.text,
      coverUrl: _coverUrl,
      showStats: _showStats,
      showAchievements: _showAchievements,
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Postcard updated — see it in Social')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Customize Postcard', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          const SectionHeader(title: 'Live preview', subtitle: 'This is how trekkers see you in Social'),
          const SizedBox(height: 12),
          PersonPostcardCard(person: _draft()),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Theme'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final id in PostcardThemes.ids)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _themeId = id),
                    child: Column(children: [
                      Container(
                        width: double.infinity,
                        height: 52,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: PostcardThemes.forId(id), begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _themeId == id ? AppColors.accent : Colors.transparent, width: 3),
                        ),
                        child: _themeId == id ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                      const SizedBox(height: 5),
                      Text(id[0].toUpperCase() + id.substring(1), style: bodyStyle(12, weight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Your quote'),
          const SizedBox(height: 10),
          TextField(
            controller: _quote,
            maxLines: 2,
            style: bodyStyle(15),
            decoration: InputDecoration(
              hintText: 'A line trekkers will see on your postcard…',
              hintStyle: bodyStyle(15, color: AppColors.muted),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.pine)),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Cover photo'),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final e in ExpeditionRepository.all)
                GestureDetector(
                  onTap: () => setState(() => _coverUrl = e.coverUrl),
                  child: Container(
                    width: 112,
                    height: 74,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _coverUrl == e.coverUrl ? AppColors.accent : Colors.transparent, width: 3),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(fit: StackFit.expand, children: [
                      NetworkPhoto(url: e.coverUrl, width: 112, height: 74),
                      if (_coverUrl == e.coverUrl)
                        const Positioned(
                          right: 6,
                          top: 6,
                          child: CircleAvatar(radius: 10, backgroundColor: AppColors.accent, child: Icon(Icons.check, size: 12, color: Colors.white)),
                        ),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Show on postcard'),
          const SizedBox(height: 8),
          Container(
            decoration: cardDecoration(radius: 20),
            child: Column(children: [
              SwitchListTile(
                value: _showStats,
                onChanged: (v) => setState(() => _showStats = v),
                activeThumbColor: AppColors.pine,
                title: Text('Statistics', style: bodyStyle(14.5, weight: FontWeight.w600)),
                subtitle: Text('Kilometres, expeditions, checkpoints, steps', style: bodyStyle(12.5, color: AppColors.muted)),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18, color: AppColors.border),
              SwitchListTile(
                value: _showAchievements,
                onChanged: (v) => setState(() => _showAchievements = v),
                activeThumbColor: AppColors.pine,
                title: Text('Achievement badges', style: bodyStyle(14.5, weight: FontWeight.w600)),
                subtitle: Text('Your earned badges row', style: bodyStyle(12.5, color: AppColors.muted)),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          PrimaryButton(text: 'Save Postcard', icon: Icons.check, onPressed: _save),
        ],
      ),
    );
  }
}
