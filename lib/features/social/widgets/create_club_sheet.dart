import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/features/social/widgets/person_postcard_card.dart';
import 'package:summora/shared/widgets/primary_button.dart';

Future<void> showCreateClubSheet(BuildContext context, AppController controller) {
  final nameCtrl = TextEditingController();
  final invited = <String>{};
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (context, setSheet) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  Text('Create a club', style: displayStyle(24)),
                  const SizedBox(height: 6),
                  Text('You will be the leader. A secret code is generated — share it so others can join your club.',
                      style: bodyStyle(13.5, color: AppColors.muted, height: 1.5)),
                  const SizedBox(height: 18),
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    style: bodyStyle(15),
                    decoration: InputDecoration(
                      hintText: 'Club name (e.g. Weekend Warriors)',
                      hintStyle: bodyStyle(15, color: AppColors.muted),
                      filled: true,
                      fillColor: AppColors.bg,
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.pine)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Invite trekkers', style: bodyStyle(14, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final p in SocialRepository.samplePeople)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.pine,
                      title: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text(p.name, style: bodyStyle(14))),

                      ]),
                      subtitle: Text(p.location, style: bodyStyle(12, color: AppColors.muted)),
                      secondary: PersonPostcardCard.avatarFor(p, 36),
                      value: invited.contains(p.id),
                      onChanged: (v) => setSheet(() {
                        if (v == true) {
                          invited.add(p.id);
                        } else {
                          invited.remove(p.id);
                        }
                      }),
                    ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    text: 'Create Club',
                    icon: Icons.groups_outlined,
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) {
                        ScaffoldMessenger.of(sheetCtx).showSnackBar(const SnackBar(content: Text('Give your club a name first')));
                        return;
                      }
                      final club = controller.createClub(
                        name: name,
                        inviteIds: invited.toList(),
                        reservedCodes: SocialRepository.allClubCodes(controller),
                      );
                      Navigator.pop(sheetCtx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: club.id, controller: controller)));
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('You can kick members out later from the club page — leaders only.',
                      textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12, color: AppColors.muted)),
                ]),
              ),
            ),
          );
        },
      );
    },
  );
}
