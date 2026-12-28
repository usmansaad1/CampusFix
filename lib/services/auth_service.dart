import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

/// A login or sign up problem with a message we can show to the user.
class AuthFailure implements Exception {
  final String message;
  final String? code;

  const AuthFailure(this.message, {this.code});

  @override
  String toString() => message;
}

/// Handles sign up, login, logout and the logged-in user's profile.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? _currentUser;

  /// The logged-in user's profile (null when logged out).
  AppUser? get currentUser => _currentUser;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(Collections.users);

  /// Creates the account, saves the profile and sends a verification email.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String department,
    String phone = '',
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;

    final profile = AppUser(
      id: user.uid,
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: Helpers.detectRole(email),
      department: department,
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    await _users.doc(user.uid).set(profile.toMap());
    await user.updateDisplayName(profile.name);

    if (AppConfig.requireEmailVerification) {
      await user.sendEmailVerification();
    }
    // The user logs in after verifying their email.
    await _auth.signOut();
  }

  /// Logs in and returns the user's profile.
  Future<AppUser> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    final profile = await _loadProfile(user.uid);

    if (profile == null) {
      await _auth.signOut();
      throw const AuthFailure(
        'Your profile was not found. Please contact the CampusFix team.',
      );
    }

    if (_mustVerify(profile, user)) {
      try {
        await user.sendEmailVerification();
      } catch (_) {
        // Firebase limits how often this email can be sent; ignore.
      }
      await _auth.signOut();
      throw const AuthFailure(
        'Please verify your email first. We have sent a verification link to your inbox.',
        code: 'email-not-verified',
      );
    }

    _currentUser = profile;
    return profile;
  }

  /// Used by the Splash screen to keep users logged in between app launches.
  Future<AppUser?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      await user.reload();
    } catch (_) {
      // No internet: continue with the cached user.
    }
    final refreshed = _auth.currentUser;
    if (refreshed == null) return null;

    final profile = await _loadProfile(refreshed.uid);
    if (profile == null || _mustVerify(profile, refreshed)) {
      await _auth.signOut();
      return null;
    }

    _currentUser = profile;
    return profile;
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateProfile({
    required String name,
    required String department,
    required String phone,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    await _users.doc(user.id).update({
      'name': name.trim(),
      'department': department,
      'phone': phone.trim(),
    });
    _currentUser = user.copyWith(
      name: name.trim(),
      department: department,
      phone: phone.trim(),
    );
  }

  Future<void> logout() async {
    _currentUser = null;
    await _auth.signOut();
  }

  bool _mustVerify(AppUser profile, User user) {
    return AppConfig.requireEmailVerification &&
        !profile.isAdmin &&
        !user.emailVerified;
  }

  Future<AppUser?> _loadProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return AppUser.fromMap(snapshot.id, data);
  }

  /// Converts Firebase errors into simple messages for the user.
  static String messageFor(Object error) {
    if (error is AuthFailure) return error.message;
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
        case 'invalid-login-credentials':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'invalid-email':
          return 'This email address is not valid.';
        case 'weak-password':
          return 'Password is too weak. Use at least 8 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a few minutes and try again.';
        case 'network-request-failed':
          return 'No internet connection. Please check your network.';
        case 'user-disabled':
          return 'This account has been disabled.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    if (error is FirebaseException) {
      return error.message ?? 'Something went wrong. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
