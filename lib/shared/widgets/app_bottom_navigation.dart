import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';

/// Bottom navigation: Home · Explore (2nd) · My Journey (middle) · Social · Profile.
class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const AppBottomNavigation({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(children: [
        _item(0, Icons.home_outlined, Icons.home, 'Home'),
        _item(1, Icons.explore_outlined, Icons.explore, 'Explore'),
        _item(2, Icons.route_outlined, Icons.route, 'My Journey'),
        _item(3, Icons.group_outlined, Icons.group, 'Social'),
        _item(4, Icons.person_outline, Icons.person, 'Profile'),
      ]),
    );
  }

  Widget _item(int index, IconData icon, IconData activeIcon, String label) {
    final active = currentIndex == index;
    final color = active ? AppColors.pine : AppColors.stone;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(active ? activeIcon : icon, size: 23, color: color),
            const SizedBox(height: 3),
            Text(label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                )),
            const SizedBox(height: 3),
            Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: active ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
