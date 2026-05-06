import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_session.dart';
import 'app_environment.dart';

class AuthService {
  AuthService();

  final StreamController<AuthSession?> _demoAuthController =
      StreamController<AuthSession?>.broadcast();

  Stream<AuthSession?> authStateChanges() {
    if (AppEnvironment.firebaseReady) {
      return FirebaseAuth.instance.authStateChanges().map((user) {
        if (user == null) {
          return null;
        }

        return AuthSession(
          uid: user.uid,
          email: (user.email ?? '').toLowerCase(),
        );
      });
    }

    return _demoAuthController.stream;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (AppEnvironment.firebaseReady) {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return;
    }

    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    final normalizedEmail = email.trim().toLowerCase();
    _demoAuthController.add(
      AuthSession(
        uid: normalizedEmail == 'admin@visionattend.com'
            ? 'demo-admin'
            : 'demo-employee',
        email: normalizedEmail,
      ),
    );
  }

  Future<void> registerEmployee({
    required String fullName,
    required String employeeId,
    required String email,
    required String password,
    required String department,
  }) async {
    if (!AppEnvironment.firebaseReady) {
      throw const AuthException(
        'Firebase config is required before new accounts can be registered.',
      );
    }

    final cleanFullName = fullName.trim().toUpperCase();
    final cleanEmployeeId = employeeId.trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final cleanEmail = email.trim().toLowerCase();
    final cleanDepartment = department.trim().toUpperCase();

    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw const AuthException('Unable to create account.');
    }

    try {
      await user.updateDisplayName(cleanFullName);
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'employee_id': cleanEmployeeId,
        'full_name': cleanFullName,
        'email': cleanEmail,
        'department': cleanDepartment,
        'role': 'employee',
      });
    } catch (_) {
      try {
        await user.delete();
      } catch (_) {
        await FirebaseAuth.instance.signOut();
      }

      throw const AuthException(
        'Register failed while saving profile. Check Firestore rules and try again.',
      );
    }
  }

  Future<void> sendPasswordReset({required String email}) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (!normalizedEmail.contains('@')) {
      throw const AuthException('Enter your email first.');
    }

    if (!AppEnvironment.firebaseReady) {
      throw const AuthException(
        'Password reset is available after Firebase config is added.',
      );
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: normalizedEmail);
    } on FirebaseAuthException catch (error) {
      switch (error.code) {
        case 'invalid-email':
          throw const AuthException('Enter a valid email address.');
        case 'user-not-found':
          throw const AuthException(
            'No Firebase Authentication account found for this email.',
          );
        case 'operation-not-allowed':
          throw const AuthException(
            'Enable Email/Password sign-in in Firebase Authentication first.',
          );
        case 'too-many-requests':
          throw const AuthException(
            'Too many reset attempts. Wait a while and try again.',
          );
        case 'network-request-failed':
          throw const AuthException(
            'Network error. Check internet connection and try again.',
          );
        default:
          throw AuthException(
            'Unable to send reset email. Firebase error: ${error.code}.',
          );
      }
    }
  }

  Future<void> signOut() async {
    if (AppEnvironment.firebaseReady) {
      await FirebaseAuth.instance.signOut();
      return;
    }

    _demoAuthController.add(null);
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
