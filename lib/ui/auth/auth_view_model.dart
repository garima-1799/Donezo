
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_profile_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository, this._userProfileRepository) {
    _currentUser = _repository.currentUser;

    _authSubscription = _repository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  final UserProfileRepository _userProfileRepository;

  late final StreamSubscription<User?> _authSubscription;

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  bool isLoading = false;
  String? errorMessage;

  Future<bool> signInWithEmail(String email, String password) {
    return _execute(() async {
      await _repository.signInWithEmail(email, password);
      await _syncProfile();
    });
  }

  Future<bool> registerWithEmail(
      String email,
      String password, {
        required String displayName,
        String bio = '',
      }) {
    return _execute(() async {
      await _repository.registerWithEmail(email, password);
      await _syncProfile(displayName: displayName, bio: bio);
    });
  }

  Future<bool> signInWithGoogle() {
    return _execute(() async {
      await _repository.signInWithGoogle();
      await _syncProfile();
    });
  }

  Future<void> _syncProfile({
    String? displayName,
    String? bio,
  }) async {
    final user = _repository.currentUser;
    if (user == null) return;

    await _userProfileRepository.createOrUpdateProfile(
      user: user,
      displayName: displayName,
      bio: bio,
    );
  }

  Future<bool> resetPassword(String email) {
    return _execute(() => _repository.resetPassword(email));
  }

  Future<bool> signOut() {
    return _execute(_repository.signOut);
  }

  Future<bool> _execute(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _friendlyAuthError(e);
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
        return 'No account exists for this email. Create an account first.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Please sign in.';
      case 'weak-password':
        return 'Choose a stronger password with at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Console.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
