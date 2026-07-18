import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Shows a contact/profile picture, or initials if there isn't one yet.
///
/// Pass [localFile] for an unsaved, just-picked image (edit screens, before
/// the Cloudinary upload finishes) -- it takes priority so the user sees an
/// instant preview. Pass [imageUrl] for the persisted Cloudinary URL, which
/// is cached on-device via `cached_network_image` so previously-seen photos
/// still show up while offline.
class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final File? localFile;
  final String initials;
  final double radius;
  final VoidCallback? onTap;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.localFile,
    required this.initials,
    this.radius = 28,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasLocalFile = localFile != null && localFile!.existsSync();
    final hasNetworkImage = !hasLocalFile && imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget avatar;
    if (hasLocalFile) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        backgroundImage: FileImage(localFile!),
      );
    } else if (hasNetworkImage) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl!,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            placeholder: (_, __) => _InitialsLabel(initials: initials, radius: radius, scheme: scheme),
            errorWidget: (_, __, ___) => _InitialsLabel(initials: initials, radius: radius, scheme: scheme),
          ),
        ),
      );
    } else {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        child: _InitialsLabel(initials: initials, radius: radius, scheme: scheme),
      );
    }

    if (onTap == null) return avatar;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          avatar,
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.surface, width: 2),
            ),
            child: Icon(Icons.camera_alt, size: radius * 0.32, color: scheme.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _InitialsLabel extends StatelessWidget {
  final String initials;
  final double radius;
  final ColorScheme scheme;
  const _InitialsLabel({required this.initials, required this.radius, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Text(
      initials,
      style: TextStyle(
        color: scheme.onPrimaryContainer,
        fontWeight: FontWeight.w700,
        fontSize: radius * 0.65,
      ),
    );
  }
}
