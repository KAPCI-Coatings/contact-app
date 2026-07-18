import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../services/contact_service.dart';
import '../services/search_history_service.dart';
import '../widgets/expandable_contact_tile.dart';
import 'contact_detail_screen.dart';
import 'search_history_screen.dart';

class ContactSearchScreen extends StatefulWidget {
  const ContactSearchScreen({super.key});

  @override
  State<ContactSearchScreen> createState() => _ContactSearchScreenState();
}

class _ContactSearchScreenState extends State<ContactSearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _historyDebounce;

  String _query = '';
  ContactSortOption _sort = ContactSortOption.nameAsc;
  String? _department; // null == all departments

  @override
  void initState() {
    super.initState();
    context.read<SearchHistoryService>().ensureLoaded();
    // Autofocus the field the instant this screen opens, so the keyboard is
    // already up and ready to type.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _historyDebounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _historyDebounce?.cancel();
    if (value.trim().isEmpty) return;
    // Record to history after the user pauses typing, rather than on every
    // keystroke, so history doesn't fill up with partial fragments.
    _historyDebounce = Timer(const Duration(milliseconds: 900), () {
      context.read<SearchHistoryService>().record(value);
    });
  }

  void _applyQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: value.length));
    setState(() => _query = value);
    context.read<SearchHistoryService>().record(value);
  }

  Future<void> _openHistory() async {
    final selected = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SearchHistoryScreen()),
    );
    if (selected != null) _applyQuery(selected);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final contactService = context.watch<ContactService>();
    final historyService = context.watch<SearchHistoryService>();

    List<Contact> results = [];
    if (_query.trim().isNotEmpty || _department != null) {
      results = contactService.all.where((c) {
        final matchesQuery = _query.trim().isEmpty || c.matches(_query);
        final matchesDept = _department == null || c.department == _department;
        return matchesQuery && matchesDept;
      }).toList();
      results.sort(_sort.comparator);
    }

    final showResults = _query.trim().isNotEmpty || _department != null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          onSubmitted: (value) => context.read<SearchHistoryService>().record(value),
          decoration: InputDecoration(
            hintText: context.tr('searchHint'),
            border: InputBorder.none,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => _onQueryChanged(''),
                  ),
          ),
        ),
        actions: [
          PopupMenuButton<ContactSortOption>(
            tooltip: context.tr('sortBy'),
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: ContactSortOption.nameAsc,
                checked: _sort == ContactSortOption.nameAsc,
                child: Text(context.tr('sortNameAZ')),
              ),
              CheckedPopupMenuItem(
                value: ContactSortOption.nameDesc,
                checked: _sort == ContactSortOption.nameDesc,
                child: Text(context.tr('sortNameZA')),
              ),
              CheckedPopupMenuItem(
                value: ContactSortOption.department,
                checked: _sort == ContactSortOption.department,
                child: Text(context.tr('sortDepartment')),
              ),
              CheckedPopupMenuItem(
                value: ContactSortOption.division,
                checked: _sort == ContactSortOption.division,
                child: Text(context.tr('sortDivision')),
              ),
            ],
          ),
          IconButton(
            tooltip: context.tr('searchHistory'),
            icon: const Icon(Icons.history_rounded),
            onPressed: _openHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          if (contactService.distinctDepartments.isNotEmpty)
            _DepartmentFilterBar(
              departments: contactService.distinctDepartments,
              selected: _department,
              onSelected: (dept) => setState(() => _department = dept),
            ),
          Expanded(
            child: !showResults
                ? _RecentSearchesView(
                    recent: historyService.recent,
                    onTapQuery: _applyQuery,
                    onSeeAll: _openHistory,
                  )
                : results.isEmpty
                    ? _NoResults()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final contact = results[index];
                          return ExpandableContactTile(
                            contact: contact,
                            searchQuery: _query,
                            onOpenDetail: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => ContactDetailScreen(contactId: contact.id!)),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _DepartmentFilterBar extends StatelessWidget {
  final List<String> departments;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _DepartmentFilterBar({required this.departments, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(context.tr('allDepartments')),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final dept in departments)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(dept),
                selected: selected == dept,
                onSelected: (_) => onSelected(dept),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentSearchesView extends StatelessWidget {
  final List<SearchHistoryEntry> recent;
  final ValueChanged<String> onTapQuery;
  final VoidCallback onSeeAll;

  const _RecentSearchesView({required this.recent, required this.onTapQuery, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (recent.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_rounded, size: 56, color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                context.tr('startTypingToSearch'),
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('recentSearches'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextButton(onPressed: onSeeAll, child: Text(context.tr('seeAll'))),
          ],
        ),
        const SizedBox(height: 4),
        for (final entry in recent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_rounded),
            title: Text(entry.query),
            onTap: () => onTapQuery(entry.query),
          ),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              context.tr('noMatchingContacts'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('noMatchingContactsHint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
