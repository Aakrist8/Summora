import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:summora/core/constants/app_strings.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/repositories/app_controller.dart';

class GreetingHeader extends StatelessWidget {
  final AppController controller;
  final VoidCallback onOpenProfile;
  final VoidCallback onSearch;
  const GreetingHeader({super.key, required this.controller, required this.onOpenProfile, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final firstName = controller.userName.split(' ').first;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const LogoMark(),
        const SizedBox(width: 10),
        Text(AppStrings.appName, style: displayStyle(21, weight: FontWeight.w700)),
        const Spacer(),
        IconButton(
          onPressed: onSearch,
          icon: const Icon(Icons.search, color: AppColors.pineDark),
        ),
        AvatarCircle(initials: controller.initials, onTap: onOpenProfile),
      ]),
      const SizedBox(height: 22),
      Text(DateFormat('EEEE, d MMMM').format(now).toUpperCase(),
          style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Text('$greeting, $firstName', style: displayStyle(30)),
      const SizedBox(height: 4),
      Text('Every walk moves you closer to the mountains.', style: bodyStyle(14.5, color: AppColors.muted)),
    ]);
  }
}
