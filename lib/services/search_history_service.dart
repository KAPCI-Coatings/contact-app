import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryEntry {
  final String query;
  final DateTime timestamp;
  SearchHistoryEntry({required this.query, required this.timestamp});

  Map<String, dynamic> toJson() => {
        'query': query,
        'timestamp': timestamp.toIso8601String(),
      };

  factory SearchHistoryEntry.fromJson(Map<String, dynamic> json) => SearchHistoryEntry(
        query: json['query'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

/// Search history is intentionally local-only (per device), not synced to
/// Firestore -- it's a personal UX convenience, not account data. Persisted
/// via shared_preferences as a JSON-encoded list, newest first.
class SearchHistoryService extends ChangeNotifier {
  static const _key = 'contact_search_history';
  static const _maxEntries = 50;
  static const _maxRecent = 6;

  List<SearchHistoryEntry> _entries = [];
  bool _loaded = false;

  List<SearchHistoryEntry> get all => _entries;
  List<SearchHistoryEntry> get recent => _entries.take(_maxRecent).toList();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        _entries = list
            .map((e) => SearchHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _entries = [];
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await load();
  }

  Future<void> record(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    // De-duplicate case-insensitively, keeping the most recent occurrence on top.
    _entries.removeWhere((e) => e.query.toLowerCase() == trimmed.toLowerCase());
    _entries.insert(0, SearchHistoryEntry(query: trimmed, timestamp: DateTime.now()));
    if (_entries.length > _maxEntries) {
      _entries = _entries.sublist(0, _maxEntries);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeEntry(String query) async {
    _entries.removeWhere((e) => e.query == query);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _entries = [];
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }
}
