import 'package:flutter/material.dart';

import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/authentication/screens/sign_in_screen.dart';
import 'package:summora/features/onboarding/widgets/onboarding_page.dart';
import 'package:summora/shared/widgets/primary_button.dart';
import 'package:summora/core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final AppController controller;
  const OnboardingScreen({super.key, required this.controller});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;
  bool _showAuth = false;

  static const _pages = [
    (
      Icons.directions_walk,
      'Walk the real world',
      'SummitTrail counts your everyday steps with your phone’s motion sensor — at work, at home, on your commute.',
    ),
    (
      Icons.terrain_outlined,
      'Climb virtual mountains',
      'Your steps move you along famous routes like Everest Base Camp and the Annapurna Circuit, kilometre by kilometre.',
    ),
    (
      Icons.location_on_outlined,
      'Unlock checkpoints',
      'Reach Lukla, Namche Bazaar, Tengboche and beyond. Every checkpoint unlocks a digital trail postcard with that place’s story.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showAuth) {
      return SignInScreen(
        controller: widget.controller,
        onContinue: (name) => widget.controller.completeOnboarding(name: name),
      );
    }
    final isLast = _page == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: TopoBackground(
        seed: 2,
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  return OnboardingPage(icon: p.$1, title: p.$2, body: p.$3);
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < _pages.length; i++)
                  Container(
                    width: i == _page ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.accent : AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: PrimaryButton(
                text: isLast ? 'Get Started' : 'Continue',
                icon: isLast ? Icons.flag_outlined : Icons.arrow_forward,
                onPressed: () {
                  if (isLast) {
                    setState(() => _showAuth = true);
                  } else {
                    _pageController.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                  }
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
