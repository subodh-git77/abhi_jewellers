import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  bool _isLoading = false;

  // 🔐 ROLE SYSTEM
  String _role = "user";

  User? get user => _user;
  bool get isLoading => _isLoading;

  // ✅ ADMIN CHECK
  bool get isAdmin => _role == "admin";

  // 🔄 INIT (AUTO LOGIN + ROLE FETCH)
  void initAuth() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;

      if (_user != null) {
        await fetchUserRole(_user!.uid);
      } else {
        _role = "user";
      }

      notifyListeners();
    });
  }

  // 🔥 FETCH ROLE FROM FIRESTORE
  Future<void> fetchUserRole(String uid) async {
    try {
      final doc =
          await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        _role = doc.data()?['role'] ?? "user";
      } else {
        _role = "user";
      }
    } catch (e) {
      _role = "user";
    }
  }

  // 🔐 LOGIN
  Future<String?> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final credential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = credential.user;

      // 🔥 FETCH ROLE AFTER LOGIN
      if (_user != null) {
        await fetchUserRole(_user!.uid);
      }

      _isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Login failed";
    }
  }

  // 📝 SIGNUP
  Future<String?> signup(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = credential.user;

      // 🔥 CREATE USER IN FIRESTORE
      if (_user != null) {
        await _firestore.collection('users').doc(_user!.uid).set({
          'email': email,
          'role': 'user', // ✅ IMPORTANT (NOT isAdmin)
          'createdAt': Timestamp.now(),
        });
      }

      _role = "user";

      _isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Signup failed";
    }
  }

  // 🚪 LOGOUT
  Future<void> logout() async {
    await _auth.signOut();

    _user = null;
    _role = "user";

    notifyListeners();
  }
}
