import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/contact_service.dart';
import '../widgets/expandable_contact_tile.dart';
import 'contact_detail_screen.dart';
import 'contact_edit_screen.dart';
import 'contact_search_screen.dart';

class ContactsTab extends StatelessWidget {
  const ContactsTab({super.key});

  void _openAddContact(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ContactEditScreen()),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ContactSearchScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('contacts')),
        actions: [
          IconButton(
            tooltip: context.tr('search'),
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _openSearch(context),
          ),
          IconButton(
            tooltip: context.tr('addContact'),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () => _openAddContact(context),
          ),
        ],
      ),
      body: Consumer<ContactService>(
        builder: (context, service, _) {
          if (service.isLoading && service.all.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final contacts = service.all;
          if (contacts.isEmpty) {
            return const _EmptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: contacts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ExpandableContactTile(
                contact: contact,
                onOpenDetail: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ContactDetailScreen(contactId: contact.id!)),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddContact(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(context.tr('addContact')),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.contacts_outlined, size: 64, color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              context.tr('noContactsYet'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('noContactsHint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
