import 'dart:async';


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/cupertino.dart';

import '../models/user_profile.dart';

class AuthResult {
  final bool success;
  final String? errorKey;
  AuthResult.success() : success = true, errorKey = null;
  AuthResult.failure(this.errorKey) : success = false;
}

/// The synthetic-auth-domain trick: Firebase Auth needs an email/password
/// pair, but this app wants **username** to be the required login
/// identifier and real email to be optional profile data. So we derive a
/// fake-but-unique "auth email" from the username and use that internally.
/// This also gives us username-uniqueness for free -- Firebase rejects a
/// second signup with the same derived email as `email-already-in-use`.
String _authEmailFor(String username) => '${username.trim().toLowerCase()}@contactapp.local';

class AuthService extends ChangeNotifier {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserProfile? _currentUser;
  bool _isInitializing = true;
  StreamSubscription<fb_auth.User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitializing => _isInitializing;

  static final RegExp usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  /// Starts listening to Firebase Auth's own session persistence. Firebase
  /// keeps the user signed in across app restarts automatically -- there's
  /// no need for a manual shared_preferences session flag like a
  /// non-backed app would use.
  void start() {
    _authSub = _auth.authStateChanges().listen((user) async {
      await _profileSub?.cancel();
      if (user == null) {
        _currentUser = null;
        _isInitializing = false;
        notifyListeners();
        return;
      }
      // Listen to the profile doc so edits made anywhere reflect live,
      // consistent with the "look up by id, don't cache" pattern used for
      // contacts.
      _profileSub = _db.collection('users').doc(user.uid).snapshots().listen((doc) {
        if (doc.exists) {
          _currentUser = UserProfile.fromFirestore(user.uid, doc.data()!);
        }
        _isInitializing = false;
        notifyListeners();
      });
    });
  }

  Future<AuthResult> register({
    required String username,
    required String name,
    required String password,
    String? email,
    String? phone,
  }) async
  {
    final cleanUsername = username.trim();
    if (!usernamePattern.hasMatch(cleanUsername)) {
      return AuthResult.failure('usernameInvalid');
    }
    if (name.trim().isEmpty) return AuthResult.failure('pleaseEnterName');
    if (password.length < 6) return AuthResult.failure('passwordTooShort');
    if (email != null && email.trim().isNotEmpty && !_looksLikeEmail(email)) {
      return AuthResult.failure('invalidEmail');
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _authEmailFor(cleanUsername),
        password: password,
      );
      final uid = credential.user!.uid;

      final profile = UserProfile(
        uid: uid,
        username: cleanUsername,
        name: name.trim(),
        email: (email == null || email.trim().isEmpty) ? null : email.trim(),
        phone: (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      );
      await _db.collection('users').doc(uid).set(profile.toFirestore());

      return AuthResult.success();
    } on fb_auth.FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseError(e.code));
    } catch (_) {
      return AuthResult.failure('genericAuthError');
    }
  }

  Future<AuthResult> login({required String username, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: _authEmailFor(username),
        password: password,
      );
      return AuthResult.success();
    } on fb_auth.FirebaseAuthException catch (e) {
      return AuthResult.failure(_mapFirebaseError(e.code));
    } catch (_) {
      return AuthResult.failure('genericAuthError');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> updateProfile(UserProfile updated) async {
    await _db.collection('users').doc(updated.uid).set(updated.toFirestore());
    // The live snapshot listener above will update _currentUser and notify.
  }

  bool _looksLikeEmail(String value) => value.contains('@') && value.contains('.');

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'usernameTaken';
      case 'user-not-found':
        return 'noAccountFound';
      case 'wrong-password':
      case 'invalid-credential':
        return 'incorrectPassword';
      case 'weak-password':
        return 'passwordTooShort';
      default:
        return 'genericAuthError';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
