import 'package:flutter/material.dart';

import 'package:summora/core/constants/app_strings.dart';
import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/core/widgets/topo_background.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/features/authentication/services/auth_service.dart';
import 'package:summora/features/authentication/widgets/auth_form.dart';

/// Create-account / sign-in step shown after onboarding (and reachable
/// standalone). Local-only in this version — see [AuthService].
class SignInScreen extends StatelessWidget {
  final AppController controller;
  final ValueChanged<String?>? onContinue;
  const SignInScreen({super.key, required this.controller, this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: TopoBackground(
        seed: 5,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            children: [
              const Center(child: LogoMark(size: 54)),
              const SizedBox(height: 16),
              Center(child: Text(AppStrings.appName, style: displayStyle(24, weight: FontWeight.w700))),
              const SizedBox(height: 28),
              Text('Welcome, explorer', style: displayStyle(28), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text('Tell us your name and choose your first mountain. Your everyday steps will do the climbing.',
                  style: bodyStyle(15, color: AppColors.muted, height: 1.6), textAlign: TextAlign.center),
              const SizedBox(height: 28),
              AuthForm(
                initialName: '',
                onContinue: onContinue ?? (name) => AuthService().signInLocally(controller, name: name),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
