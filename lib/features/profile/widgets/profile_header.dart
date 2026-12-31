import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/data/repositories/app_controller.dart';

/// YatraAhead-style profile header: photo avatar (tap pencil to edit),
/// full name, member-since, and contact detail lines when set.
class ProfileHeader extends StatelessWidget {
  final AppController controller;
  final VoidCallback onEditProfile;
  const ProfileHeader({super.key, required this.controller, required this.onEditProfile});

  @override
  Widget build(BuildContext context) {
    final path = controller.profilePhotoPath;
    final hasPhoto = path != null && path.isNotEmpty && File(path).existsSync();
    final details = <(IconData, String)>[
      if (controller.email.isNotEmpty) (Icons.email_outlined, controller.email),
      if (controller.contactLocation.isNotEmpty) (Icons.location_on_outlined, controller.contactLocation),
      if (controller.phone.isNotEmpty) (Icons.phone_outlined, controller.phone),
    ];
    return Column(children: [
      Center(
        child: Stack(children: [
          Container(
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            padding: const EdgeInsets.all(3),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: AppColors.pine,
              backgroundImage: hasPhoto ? FileImage(File(path)) : null,
              child: hasPhoto
                  ? null
                  : Text(controller.initials, style: GoogleFonts.inter(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 2,
            child: GestureDetector(
              onTap: onEditProfile,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                child: const Icon(Icons.edit, size: 13, color: Colors.white),
              ),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(controller.userName, style: displayStyle(26), textAlign: TextAlign.center),
        ),
      ),
      const SizedBox(height: 4),
      Center(child: Text('Member since ${fmtDate(controller.joinedDate)}', style: bodyStyle(13, color: AppColors.muted))),
      for (final (icon, text) in details)
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: AppColors.muted),
            const SizedBox(width: 5),
            Text(text, style: bodyStyle(13, color: AppColors.muted)),
          ]),
        ),
      if (controller.bio.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(36, 10, 36, 0),
          child: Text(controller.bio, textAlign: TextAlign.center, style: bodyStyle(13.5, color: const Color(0xFF35423B), height: 1.5)),
        ),
    ]);
  }
}
