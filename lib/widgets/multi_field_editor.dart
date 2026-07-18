import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Editable list of text fields (e.g. multiple phone numbers or emails)
/// with add/remove controls.
class MultiFieldEditor extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<TextEditingController> controllers;
  final TextInputType keyboardType;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;
  final String hint;

  const MultiFieldEditor({
    super.key,
    required this.label,
    required this.icon,
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
    this.keyboardType = TextInputType.text,
    this.hint = '',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.tr('add')),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (controllers.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              context.tr('none'),
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
          ),
        ...List.generate(controllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controllers[index],
                    keyboardType: keyboardType,
                    decoration: InputDecoration(hintText: hint),
                  ),
                ),
                IconButton(
                  onPressed: () => onRemove(index),
                  icon: const Icon(Icons.close_rounded),
                  color: scheme.error,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
