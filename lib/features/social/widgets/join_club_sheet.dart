import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/social/repositories/social_repository.dart';
import 'package:summora/features/social/screens/club_detail_screen.dart';
import 'package:summora/shared/widgets/primary_button.dart';

Future<void> showJoinClubSheet(BuildContext context, AppController controller) {
  final codeCtrl = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Text('Join a club', style: displayStyle(24)),
            const SizedBox(height: 6),
            Text('Enter the secret code from your club leader — for example EVEREST-101.',
                style: bodyStyle(13.5, color: AppColors.muted, height: 1.5)),
            const SizedBox(height: 18),
            TextField(
              controller: codeCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              style: bodyStyle(16, weight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: 'Secret code',
                hintStyle: bodyStyle(16, color: AppColors.muted),
                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.muted, size: 20),
                filled: true,
                fillColor: AppColors.bg,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.pine)),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Join Club',
              icon: Icons.group_add_outlined,
              onPressed: () {
                final club = SocialRepository.clubByCode(codeCtrl.text, controller);
                if (club == null) {
                  ScaffoldMessenger.of(sheetCtx).showSnackBar(const SnackBar(content: Text('No club found with that code — check and try again')));
                  return;
                }
                if (club.isUserClub) {
                  controller.joinUserClub(club.id);
                } else {
                  controller.joinSampleClub(club.id);
                }
                Navigator.pop(sheetCtx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ClubDetailScreen(clubId: club.id, controller: controller)));
              },
            ),
          ]),
        ),
      );
    },
  );
}
