import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/shared/widgets/primary_button.dart';

/// Edit profile details (mirrors YatraAhead: photo, full name, email —
/// plus phone, location and bio for SummitTrail).
class EditProfileScreen extends StatefulWidget {
  final AppController controller;
  const EditProfileScreen({super.key, required this.controller});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _location;
  late final TextEditingController _bio;
  String? _photoPath;
  bool _photoRemoved = false;
  bool _picking = false;

  AppController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: controller.userName);
    _email = TextEditingController(text: controller.email);
    _phone = TextEditingController(text: controller.phone);
    _location = TextEditingController(text: controller.contactLocation);
    _bio = TextEditingController(text: controller.bio);
    _photoPath = controller.profilePhotoPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _location.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => _picking = true);
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1024);
      if (picked == null) return;
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/profile');
      await dir.create(recursive: true);
      final target = File('${dir.path}/profile_photo.jpg');
      await File(picked.path).copy(target.path);
      setState(() {
        _photoPath = target.path;
        _photoRemoved = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not pick that photo — check camera/gallery permission')));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _save() {
    final email = _email.text.trim();
    if (email.isNotEmpty && !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid email address')));
      return;
    }
    if (_photoRemoved) controller.clearProfilePhoto();
    controller.updateProfile(
      name: _name.text,
      email: email,
      phone: _phone.text,
      location: _location.text,
      bio: _bio.text,
      photoPath: (_photoPath != null && !_photoRemoved) ? _photoPath : null,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoPath != null && !_photoRemoved && File(_photoPath!).existsSync();
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Edit Profile', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Center(
            child: Stack(children: [
              CircleAvatar(
                radius: 46,
                backgroundColor: AppColors.pine,
                backgroundImage: hasPhoto ? FileImage(File(_photoPath!)) : null,
                child: hasPhoto
                    ? null
                    : Text(controller.initials, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              Positioned(
                right: 0,
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                  child: const Icon(Icons.photo_camera_outlined, size: 14, color: Colors.white),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton.icon(onPressed: _picking ? null : () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined, size: 18), label: const Text('Gallery')),
            TextButton.icon(onPressed: _picking ? null : () => _pick(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined, size: 18), label: const Text('Camera')),
            if (hasPhoto)
              TextButton.icon(
                onPressed: () => setState(() {
                  _photoPath = null;
                  _photoRemoved = true;
                }),
                icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFB0413E)),
                label: const Text('Remove', style: TextStyle(color: Color(0xFFB0413E))),
              ),
          ]),
          const SizedBox(height: 18),
          _field('Full name', _name, Icons.person_outline),
          _field('Email', _email, Icons.email_outlined, keyboard: TextInputType.emailAddress),
          _field('Phone', _phone, Icons.phone_outlined, keyboard: TextInputType.phone),
          _field('Location', _location, Icons.location_on_outlined, hint: 'City, Country'),
          _field('Bio', _bio, Icons.short_text, hint: 'A line about your walking life…', maxLines: 3),
          const SizedBox(height: 10),
          PrimaryButton(text: 'Save Profile', icon: Icons.check, onPressed: _save),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {TextInputType? keyboard, String? hint, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: bodyStyle(15),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.muted, size: 20),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.pine)),
        ),
      ),
    );
  }
}
