import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  AuthProvider() {
    initAuth();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<User?>? _authSubscription;

  User? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String _role = 'user';
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String get role => _role;
  String? get errorMessage => _errorMessage;

  FirebaseFirestore get firestore => _firestore;

  bool get isLoggedIn => _user != null;
  bool get isAdmin => _role == 'admin';

  void initAuth() {
    _authSubscription?.cancel();

    _authSubscription = _auth.authStateChanges().listen(
      (User? firebaseUser) async {
        _user = firebaseUser;

        if (_user != null) {
          await fetchUserRole(_user!.uid);
        } else {
          _role = 'user';
        }

        _isInitialized = true;
        notifyListeners();
      },
      onError: (_) {
        _user = null;
        _role = 'user';
        _isInitialized = true;
        _errorMessage = 'Authentication error occurred';
        notifyListeners();
      },
    );
  }

  Future<void> fetchUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        _role = doc.data()?['role']?.toString() ?? 'user';
      } else {
        _role = 'user';
      }
    } catch (_) {
      _role = 'user';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _user = credential.user;

      if (_user != null) {
        await fetchUserRole(_user!.uid);
      }

      _setLoading(false);
      return null;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _errorMessage = _getAuthErrorMessage(e);
      return _errorMessage;
    } catch (_) {
      _setLoading(false);
      _errorMessage = 'Login failed. Please try again.';
      return _errorMessage;
    }
  }

  Future<String?> signup(String email, String password) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _user = credential.user;

      if (_user != null) {
        await _firestore.collection('users').doc(_user!.uid).set({
          'uid': _user!.uid,
          'email': email.trim(),
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      _role = 'user';

      _setLoading(false);
      return null;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _errorMessage = _getAuthErrorMessage(e);
      return _errorMessage;
    } catch (_) {
      _setLoading(false);
      _errorMessage = 'Signup failed. Please try again.';
      return _errorMessage;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } finally {
      _user = null;
      _role = 'user';
      _errorMessage = null;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
