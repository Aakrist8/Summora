import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';

class OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const OnboardingPage({super.key, required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          padding: const EdgeInsets.all(26),
          decoration: const BoxDecoration(color: AppColors.pineSoft, shape: BoxShape.circle),
          child: Icon(icon, size: 46, color: AppColors.pine),
        ),
        const SizedBox(height: 28),
        Text(title, style: displayStyle(28), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(body, style: bodyStyle(15, color: AppColors.muted, height: 1.6), textAlign: TextAlign.center),
      ]),
    );
  }
}
