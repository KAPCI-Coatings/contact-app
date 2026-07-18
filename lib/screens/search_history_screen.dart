import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/search_history_service.dart';

/// Full search history log. Tapping an entry pops back to the search screen
/// with that query pre-filled; the trailing "x" removes a single entry; the
/// app-bar action clears everything.
class SearchHistoryScreen extends StatelessWidget {
  const SearchHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<SearchHistoryService>();
    final scheme = Theme.of(context).colorScheme;
    final entries = history.all;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('searchHistory')),
        actions: [
          if (entries.isNotEmpty)
            IconButton(
              tooltip: context.tr('clearHistory'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmClear(context, history),
            ),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history_rounded, size: 64, color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('noSearchHistory'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('noSearchHistoryHint'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: Text(entry.query),
                  subtitle: Text(_formatTimestamp(context, entry.timestamp)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => history.removeEntry(entry.query),
                  ),
                  onTap: () => Navigator.of(context).pop(entry.query),
                );
              },
            ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return context.tr('justNow');
    if (diff.inHours < 1) return context.tr('minutesAgo', {'n': '${diff.inMinutes}'});
    if (diff.inDays < 1) return context.tr('hoursAgo', {'n': '${diff.inHours}'});
    if (diff.inDays < 7) return context.tr('daysAgo', {'n': '${diff.inDays}'});
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  void _confirmClear(BuildContext context, SearchHistoryService history) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('clearHistory')),
        content: Text(context.tr('clearHistoryConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.tr('cancel'))),
          TextButton(
            onPressed: () {
              history.clear();
              Navigator.of(dialogContext).pop();
            },
            child: Text(context.tr('clear'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}
