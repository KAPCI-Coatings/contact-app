import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../services/contact_service.dart';
import '../services/launcher_service.dart';
import '../widgets/app_avatar.dart';
import 'contact_edit_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  final String contactId;
  const ContactDetailScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactService>(
      builder: (context, service, _) {
        final matches = service.all.where((c) => c.id == contactId);
        if (matches.isEmpty) {
          // Contact was deleted; pop back.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          });
          return const Scaffold(body: SizedBox.shrink());
        }
        final contact = matches.first;
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ContactEditScreen(existing: contact)),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, service, contact),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    AppAvatar(imageUrl: contact.imageUrl, initials: contact.initials, radius: 48),
                    const SizedBox(height: 14),
                    Text(
                      contact.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (contact.department.trim().isNotEmpty || contact.division.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        [contact.department, contact.division].where((e) => e.trim().isNotEmpty).join(' • '),
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
              if (contact.mobileNumbers.isNotEmpty)
                _SectionCard(
                  title: context.tr('mobile'),
                  icon: Icons.smartphone_rounded,
                  children: contact.mobileNumbers
                      .map((n) => _ActionRow(
                            label: n,
                            actionIcon: Icons.call_rounded,
                            onTap: () => LauncherService.call(context, n),
                          ))
                      .toList(),
                ),
              if (contact.localNumbers.isNotEmpty)
                _SectionCard(
                  title: context.tr('localOffice'),
                  icon: Icons.dialpad_rounded,
                  caption: context.tr('localNumberNotCallable'),
                  children: contact.localNumbers.map((n) => _InfoRow(label: n)).toList(),
                ),
              if (contact.emails.isNotEmpty)
                _SectionCard(
                  title: context.tr('email'),
                  icon: Icons.mail_outline_rounded,
                  children: contact.emails
                      .map((e) => _ActionRow(
                            label: e,
                            actionIcon: Icons.send_rounded,
                            onTap: () => LauncherService.email(context, e),
                          ))
                      .toList(),
                ),
              if (contact.mobileNumbers.isEmpty && contact.localNumbers.isEmpty && contact.emails.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Center(
                    child: Text(
                      context.tr('noPhonesOrEmails'),
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ContactService service, Contact contact) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('deleteContact')),
        content: Text(context.tr('deleteContactConfirm', {'name': contact.name})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await service.deleteContact(contact.id!);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(context.tr('delete'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final String? caption;
  const _SectionCard({required this.title, required this.icon, required this.children, this.caption});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              if (caption != null) ...[
                const SizedBox(height: 4),
                Text(caption!, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  const _InfoRow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(label, style: const TextStyle(fontSize: 15)),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String label;
  final IconData actionIcon;
  final VoidCallback onTap;
  const _ActionRow({required this.label, required this.actionIcon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(actionIcon, size: 18, color: scheme.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
