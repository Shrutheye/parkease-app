import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../main.dart' show kDemoMode;

/// Authentication state provider using ChangeNotifier pattern.
/// Supports demo mode when Firebase is not configured.
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  // ── Getters ──
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isOwner => _user?.role.isOwner ?? false;
  bool get isDriver => _user?.role.isDriver ?? false;
  String? get userId => _user?.uid;

  AuthProvider() {
    if (!kDemoMode) {
      _initAuthListener();
    }
  }

  /// Listens to Firebase auth state changes (skipped in demo mode).
  void _initAuthListener() {
    try {
      FirebaseAuth.instance.authStateChanges().listen((User? firebaseUser) async {
        if (firebaseUser != null) {
          await _fetchUserData(firebaseUser.uid);
        } else {
          _user = null;
          notifyListeners();
        }
      });
    } catch (e) {
      log('Auth listener failed: $e', name: 'AuthProvider');
    }
  }

  /// Fetches user document from Firestore.
  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
        NotificationService().saveTokenToDatabase(uid);
      }
      notifyListeners();
    } catch (e) {
      log('Error fetching user data: $e', name: 'AuthProvider');
    }
  }

  /// Signs in with email and password.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final now = DateTime.now();
      _user = UserModel(
        uid: 'demo_${now.millisecondsSinceEpoch}',
        email: email.trim(),
        displayName: email.split('@').first,
        role: UserRole.driver,
        createdAt: now,
        updatedAt: now,
      );
      _setLoading(false);
      return true;
    }

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user != null) {
        await _fetchUserData(credential.user!.uid);
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      return false;
    } catch (e) {
      _setError('Sign in failed. Please try again.');
      log('Sign in error: $e', name: 'AuthProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Creates a new account with email and password.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
    String phoneNumber = '',
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final now = DateTime.now();
      _user = UserModel(
        uid: 'demo_${now.millisecondsSinceEpoch}',
        email: email.trim(),
        displayName: displayName.trim(),
        phoneNumber: phoneNumber,
        role: UserRole.driver,
        createdAt: now,
        updatedAt: now,
      );
      _setLoading(false);
      return true;
    }

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user != null) {
        final now = DateTime.now();
        final userModel = UserModel(
          uid: credential.user!.uid,
          email: email.trim(),
          displayName: displayName.trim(),
          phoneNumber: phoneNumber,
          role: UserRole.driver,
          createdAt: now,
          updatedAt: now,
        );
        await FirebaseFirestore.instance
            .collection(FirebaseConstants.usersCollection)
            .doc(credential.user!.uid)
            .set(userModel.toFirestore());
        _user = userModel;
        notifyListeners();
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      return false;
    } catch (e) {
      _setError('Registration failed. Please try again.');
      log('Sign up error: $e', name: 'AuthProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates the user's role after registration.
  Future<bool> selectRole(UserRole role) async {
    if (_user == null) return false;
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 400));
      _user = _user!.copyWith(role: role, updatedAt: DateTime.now());
      _setLoading(false);
      return true;
    }

    try {
      await FirebaseFirestore.instance
          .collection(FirebaseConstants.usersCollection)
          .doc(_user!.uid)
          .update({
        'role': role.value,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      _user = _user!.copyWith(role: role, updatedAt: DateTime.now());
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update role. Please try again.');
      log('Role selection error: $e', name: 'AuthProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs the user out.
  Future<void> signOut() async {
    if (kDemoMode) {
      _user = null;
      _clearError();
      notifyListeners();
      return;
    }
    try {
      await FirebaseAuth.instance.signOut();
      _user = null;
      _clearError();
      notifyListeners();
    } catch (e) {
      log('Sign out error: $e', name: 'AuthProvider');
    }
  }

  // ── Private Helpers ──

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Please enter a valid email';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
