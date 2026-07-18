import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../widgets/app_avatar.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String? _existingImageUrl;
  File? _pickedFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthService>().currentUser!;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email ?? '');
    _phoneController = TextEditingController(text: user.phone ?? '');
    _existingImageUrl = user.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      setState(() => _pickedFile = File(file.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    String? imageUrl = _existingImageUrl;
    if (_pickedFile != null) {
      final uploaded = await CloudinaryService.uploadImage(_pickedFile!);
      if (uploaded != null) {
        imageUrl = uploaded;
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('photoWillUploadLater'))),
        );
      }
    }

    final auth = context.read<AuthService>();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final updated = auth.currentUser!.copyWith(
      name: _nameController.text.trim(),
      email: email.isEmpty ? null : email,
      phone: phone.isEmpty ? null : phone,
      imageUrl: imageUrl,
      clearEmail: email.isEmpty,
      clearPhone: phone.isEmpty,
    );
    await auth.updateProfile(updated);
    if (mounted) {
      setState(() => _saving = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final username = context.read<AuthService>().currentUser!.username;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('editProfile'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: AppAvatar(
                  imageUrl: _existingImageUrl,
                  localFile: _pickedFile,
                  initials: _nameController.text.isEmpty ? '?' : _nameController.text.trim().substring(0, 1).toUpperCase(),
                  radius: 44,
                  onTap: _pickImage,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text('@$username', style: TextStyle(color: scheme.onSurfaceVariant)),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.tr('fullName'),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? context.tr('pleaseEnterName') : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: context.tr('emailOptional'),
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if (!v.contains('@') || !v.contains('.')) return context.tr('invalidEmail');
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: context.tr('phoneOptional'),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : Text(context.tr('saveChanges')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
