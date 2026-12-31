import 'package:flutter/material.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/features/authentication/providers/auth_provider.dart';
import 'package:summora/shared/widgets/primary_button.dart';

class AuthForm extends StatefulWidget {
  final String initialName;
  final ValueChanged<String?> onContinue;
  const AuthForm({super.key, required this.initialName, required this.onContinue});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _provider = AuthProvider();
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.text = widget.initialName;
    _provider.updateName(widget.initialName);
    _text.addListener(() => _provider.updateName(_text.text));
  }

  @override
  void dispose() {
    _text.dispose();
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: _text,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: bodyStyle(16),
        decoration: InputDecoration(
          hintText: 'Your name',
          hintStyle: bodyStyle(16, color: AppColors.muted),
          prefixIcon: const Icon(Icons.person_outline, color: AppColors.muted, size: 20),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.pine)),
        ),
      ),
      const SizedBox(height: 16),
      PrimaryButton(text: 'Start My Journey', icon: Icons.flag_outlined, onPressed: _submit),
      const SizedBox(height: 14),
      Text('No password needed in this version — your profile stays on this device.',
          textAlign: TextAlign.center, style: bodyStyle(12.5, color: AppColors.muted, height: 1.5)),
    ]);
  }

  void _submit() => widget.onContinue(_provider.trimmedName);
}
