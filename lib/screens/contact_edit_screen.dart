import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../services/cloudinary_service.dart';
import '../services/contact_service.dart';
import '../widgets/app_avatar.dart';
import '../widgets/multi_field_editor.dart';

class ContactEditScreen extends StatefulWidget {
  final Contact? existing;
  const ContactEditScreen({super.key, this.existing});

  @override
  State<ContactEditScreen> createState() => _ContactEditScreenState();
}

class _ContactEditScreenState extends State<ContactEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _divisionController;
  late List<TextEditingController> _localControllers;
  late List<TextEditingController> _mobileControllers;
  late List<TextEditingController> _emailControllers;

  String? _existingImageUrl;
  File? _pickedFile;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _nameController = TextEditingController(text: c?.name ?? '');
    _departmentController = TextEditingController(text: c?.department ?? '');
    _divisionController = TextEditingController(text: c?.division ?? '');
    _localControllers = (c?.localNumbers ?? []).map((e) => TextEditingController(text: e)).toList();
    _mobileControllers = (c?.mobileNumbers ?? []).map((e) => TextEditingController(text: e)).toList();
    _emailControllers = (c?.emails ?? []).map((e) => TextEditingController(text: e)).toList();
    _existingImageUrl = c?.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _departmentController.dispose();
    _divisionController.dispose();
    for (final c in _localControllers) {
      c.dispose();
    }
    for (final c in _mobileControllers) {
      c.dispose();
    }
    for (final c in _emailControllers) {
      c.dispose();
    }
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
        // Offline or upload failed -- save everything else, keep the old
        // photo, and let the user know rather than blocking the save.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('photoWillUploadLater'))),
        );
      }
    }

    final contact = Contact(
      id: widget.existing?.id,
      name: _nameController.text.trim(),
      department: _departmentController.text.trim(),
      division: _divisionController.text.trim(),
      localNumbers: _localControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      mobileNumbers: _mobileControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      emails: _emailControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      imageUrl: imageUrl,
    );

    final service = context.read<ContactService>();
    if (_isEditing) {
      await service.updateContact(contact);
    } else {
      await service.addContact(contact);
    }

    if (mounted) {
      setState(() => _saving = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? context.tr('editContact') : context.tr('newContact'))),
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
                  initials: _nameController.text.isEmpty ? '?' : Contact(name: _nameController.text).initials,
                  radius: 44,
                  onTap: _pickImage,
                ),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.tr('fullName'),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) => (v == null || v.trim().isEmpty) ? context.tr('pleaseEnterName') : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _departmentController,
                decoration: InputDecoration(
                  labelText: context.tr('department'),
                  prefixIcon: const Icon(Icons.apartment_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _divisionController,
                decoration: InputDecoration(
                  labelText: context.tr('division'),
                  prefixIcon: const Icon(Icons.account_tree_outlined),
                ),
              ),
              const SizedBox(height: 24),
              MultiFieldEditor(
                label: context.tr('mobileNumbers'),
                icon: Icons.smartphone_rounded,
                controllers: _mobileControllers,
                keyboardType: TextInputType.phone,
                hint: 'e.g. +20 100 123 4567',
                onAdd: () => setState(() => _mobileControllers.add(TextEditingController())),
                onRemove: (i) => setState(() => _mobileControllers.removeAt(i)),
              ),
              const SizedBox(height: 20),
              MultiFieldEditor(
                label: context.tr('localNumbers'),
                icon: Icons.call_rounded,
                controllers: _localControllers,
                keyboardType: TextInputType.phone,
                hint: 'e.g. 1234',
                onAdd: () => setState(() => _localControllers.add(TextEditingController())),
                onRemove: (i) => setState(() => _localControllers.removeAt(i)),
              ),
              const SizedBox(height: 20),
              MultiFieldEditor(
                label: context.tr('emails'),
                icon: Icons.mail_outline_rounded,
                controllers: _emailControllers,
                keyboardType: TextInputType.emailAddress,
                hint: 'name@company.com',
                onAdd: () => setState(() => _emailControllers.add(TextEditingController())),
                onRemove: (i) => setState(() => _emailControllers.removeAt(i)),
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
                    : Text(_isEditing ? context.tr('saveChanges') : context.tr('addContact')),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
