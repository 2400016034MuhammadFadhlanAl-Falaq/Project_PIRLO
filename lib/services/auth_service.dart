import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoggedIn = false;
  UserProfile? _currentUser;

  bool get isLoggedIn => _isLoggedIn;

  UserProfile? get currentUser => _currentUser;

  Future<void> init() async {
    final user = _auth.currentUser;

    if (user != null) {
      await _loadUser(user.uid);
    }
  }

  Future<void> _loadUser(String uid) async {
    try {
      final doc =
          await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;

        _currentUser = UserProfile(
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          phone: data['phone'],
          photoUrl: data['photoUrl'],
        );

        _isLoggedIn = true;
      }

      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<String?> login(
    String email,
    String password,
  ) async {
    try {
      if (email.trim().isEmpty) {
        return "Email wajib diisi";
      }

      if (password.trim().isEmpty) {
        return "Password wajib diisi";
      }

      final credential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await _loadUser(
        credential.user!.uid,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      if (name.trim().isEmpty) {
        return "Nama lengkap wajib diisi";
      }

      if (email.trim().isEmpty) {
        return "Email wajib diisi";
      }

      if (password.isEmpty) {
        return "Password wajib diisi";
      }

      if (password.length < 8) {
        return "Password minimal 8 karakter";
      }

      if (password != confirmPassword) {
        return "Konfirmasi password tidak sesuai";
      }

      final credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'name': name.trim(),
        'email': email.trim(),
        'phone': '',
        'photoUrl': '',
        'createdAt': Timestamp.now(),
      });

      _currentUser = UserProfile(
        name: name.trim(),
        email: email.trim(),
      );

      _isLoggedIn = true;

      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> forgotPassword(
    String email,
  ) async {
    try {
      if (email.trim().isEmpty) {
        return "Email wajib diisi";
      }

      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> updateProfile(
    String name,
    String email,
    String? phone,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      return;
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'name': name,
      'email': email,
      'phone': phone ?? '',
    });

    _currentUser = UserProfile(
      name: name,
      email: email,
      phone: phone,
    );

    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.signOut();

    _currentUser = null;

    _isLoggedIn = false;

    notifyListeners();
  }
}