import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/contact.dart';

/// Sort options offered in the search screen's sort button.
enum ContactSortOption { nameAsc, nameDesc, department, division }

extension ContactSortOptionX on ContactSortOption {
  int Function(Contact, Contact) get comparator {
    switch (this) {
      case ContactSortOption.nameAsc:
        return (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase());
      case ContactSortOption.nameDesc:
        return (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase());
      case ContactSortOption.department:
        return (a, b) {
          final byDept = a.department.toLowerCase().compareTo(b.department.toLowerCase());
          return byDept != 0 ? byDept : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        };
      case ContactSortOption.division:
        return (a, b) {
          final byDiv = a.division.toLowerCase().compareTo(b.division.toLowerCase());
          return byDiv != 0 ? byDiv : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        };
    }
  }
}

/// Contacts live at `users/{uid}/contacts/{contactId}` -- each user has
/// their own private address book. Reads/writes go through Firestore's
/// local cache, so this works offline: `snapshots()` immediately emits
/// cached data, and writes are queued and flushed automatically once
/// connectivity returns (no custom sync code needed here).
class ContactService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _uid;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  List<Contact> _contacts = [];
  bool _isLoading = false;

  List<Contact> get all => _contacts;
  bool get isLoading => _isLoading;

  /// Non-empty department values across all contacts, sorted, for the
  /// search screen's department filter.
  List<String> get distinctDepartments {
    final set = <String>{};
    for (final c in _contacts) {
      if (c.department.trim().isNotEmpty) set.add(c.department.trim());
    }
    final list = set.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  /// Call whenever the logged-in user changes (including logging out, with
  /// `uid == null`). Swaps the Firestore listener to the new user's
  /// contacts collection.
  void attachUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _contacts = [];

    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _sub = _collectionFor(uid).snapshots().listen((snapshot) {
      final list = snapshot.docs.map((d) => Contact.fromFirestore(d.id, d.data())).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _contacts = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  CollectionReference<Map<String, dynamic>> _collectionFor(String uid) =>
      _db.collection('users').doc(uid).collection('contacts');

  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = _uid;
    if (uid == null) {
      throw StateError('No user attached to ContactService.');
    }
    return _collectionFor(uid);
  }

  Future<void> addContact(Contact contact) async {
    await _collection.add(contact.toFirestore());
  }

  Future<void> updateContact(Contact contact) async {
    await _collection.doc(contact.id).set(contact.toFirestore());
  }

  Future<void> deleteContact(String id) async {
    await _collection.doc(id).delete();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
