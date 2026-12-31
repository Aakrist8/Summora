import 'dart:async';

import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/explore/screens/explore_screen.dart';
import 'package:summora/features/home/screens/home_screen.dart';
import 'package:summora/features/journey/screens/checkpoint_detail_screen.dart';
import 'package:summora/features/journey/screens/expedition_completion_screen.dart';
import 'package:summora/features/journey/screens/journey_screen.dart';
import 'package:summora/features/social/screens/social_screen.dart';
import 'package:summora/features/profile/screens/profile_screen.dart';
import 'package:summora/shared/widgets/app_bottom_navigation.dart';

class MainShell extends StatefulWidget {
  final AppController controller;
  const MainShell({super.key, required this.controller});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _overlayShowing = false;

  AppController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.addListener(_maybeDrainOverlays);
  }

  @override
  void dispose() {
    controller.removeListener(_maybeDrainOverlays);
    super.dispose();
  }

  void _goTab(int tab) {
    setState(() => _index = tab);
  }

  void _maybeDrainOverlays() {
    if (_overlayShowing) return;
    if (controller.pendingUnlocks.isEmpty && controller.pendingCompletion == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_drainOverlays()));
  }

  Future<void> _drainOverlays() async {
    if (_overlayShowing) return;
    if (!mounted) return;
    _overlayShowing = true;
    try {
      // Let the triggering frame settle before presenting a modal.
      await Future<void>.delayed(const Duration(milliseconds: 120));
      while (controller.pendingUnlocks.isNotEmpty) {
        if (!mounted) break;
        final unlock = controller.pendingUnlocks.first;
        await showCheckpointModal(context, controller, unlock);
        controller.acknowledgeUnlock(unlock);
      }
      if (controller.pendingCompletion != null && mounted) {
        final exp = controller.pendingCompletion!;
        final run = controller.pendingCompletionRun!;
        controller.acknowledgeCompletion();
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExpeditionCompletionScreen(expedition: exp, run: run, onGoTab: _goTab)),
        );
      }
    } finally {
      _overlayShowing = false;
      // Anything queued while we were showing (e.g. immediate new steps) drains next.
      if (mounted && (controller.pendingUnlocks.isNotEmpty || controller.pendingCompletion != null)) {
        _maybeDrainOverlays();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(controller: controller, onOpenProfile: () => _goTab(4), onGoTab: _goTab),
      ExploreScreen(controller: controller, onGoTab: _goTab),
      JourneyScreen(controller: controller, onGoTab: _goTab),
      SocialScreen(controller: controller, onGoTab: _goTab),
      ProfileScreen(controller: controller, onGoTab: _goTab),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: screens),
      ),
      bottomNavigationBar: AppBottomNavigation(currentIndex: _index, onTap: _goTab),
    );
  }


}
