import 'dart:async';

import 'package:flutter/material.dart';

import 'package:summora/core/constants/app_strings.dart';
import 'package:summora/core/routing/app_router.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/onboarding/screens/onboarding_screen.dart';

class SummitTrailApp extends StatefulWidget {
  final AppController controller;
  const SummitTrailApp({super.key, required this.controller});

  @override
  State<SummitTrailApp> createState() => _SummitTrailAppState();
}

class _SummitTrailAppState extends State<SummitTrailApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Phase 2: merge steps claimed by background syncs while closed.
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.mergeBackgroundPending());
      unawaited(widget.controller.refreshBackgroundStatus());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          if (!widget.controller.onboardingSeen) {
            return OnboardingScreen(controller: widget.controller);
          }
          return MainShell(controller: widget.controller);
        },
      ),
    );
  }
}
