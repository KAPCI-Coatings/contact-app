import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

class LauncherService {
  static Future<void> call(BuildContext context, String number) async {
    final cleaned = number.trim();
    final uri = Uri(scheme: 'tel', path: cleaned);
    final ok = await _launch(uri);
    if (!ok && context.mounted) {
      _showError(context, context.tr('couldNotCall', {'value': cleaned}));
    }
  }

  static Future<void> email(BuildContext context, String address, {String? subject}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: address.trim(),
      query: subject != null ? 'subject=${Uri.encodeComponent(subject)}' : null,
    );
    final ok = await _launch(uri);
    if (!ok && context.mounted) {
      _showError(context, context.tr('couldNotEmail', {'value': address}));
    }
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
