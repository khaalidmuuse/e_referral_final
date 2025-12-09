// lib/src/services/auth_service.dart
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'db_service.dart';

class AuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userDataKey = 'userData';
  static const String _userIdKey = 'userId';

  final DbService _dbService = DbService();
  final fb.FirebaseAuth _firebaseAuth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize Firebase safely
  static Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      print("Firebase already initialized or error: $e");
    }
  }

  /// 🚀 Optimized Login with Firebase + SQLite + SharedPreferences
  Future<bool> login(String email, String password) async {
    try {
      // 🔥 Firebase login
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final fbUser = cred.user;
      if (fbUser != null) {
        // ✅ Run Firestore fetch and SharedPreferences init in parallel
        final firestoreFuture =
        _firestore.collection('users').doc(fbUser.uid).get();
        final prefsFuture = SharedPreferences.getInstance();

        final results = await Future.wait([firestoreFuture, prefsFuture]);
        final doc = results[0] as DocumentSnapshot<Map<String, dynamic>>;
        final prefs = results[1] as SharedPreferences;

        User user;
        if (doc.exists && doc.data() != null) {
          user = User.fromJson(doc.data()!);
        } else {
          // Build fallback user if Firestore record is missing
          user = User(
            id: fbUser.uid,
            name: fbUser.displayName ?? 'Unknown User',
            email: fbUser.email ?? email,
            password: password,
            role: 'user',
          );
        }

        // ✅ Save user info locally (fast)
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userIdKey, fbUser.uid);
        await prefs.setString(_userDataKey, jsonEncode(user.toJson()));

        // ✅ Save user in SQLite (non-blocking background task)
        _dbService.insertOrUpdateUser(user);

        return true;
      }
    } on fb.FirebaseAuthException catch (e) {
      print("Firebase login failed: ${e.message}");
    }

    // 🧱 Local SQLite fallback (offline mode)
    final user = await _dbService.getUserByEmail(email);
    if (user != null && user.password == password) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_userIdKey, user.id);
      await prefs.setString(_userDataKey, jsonEncode(user.toJson()));
      return true;
    }

    return false;
  }

  /// Register user (Firebase + Firestore + SQLite)
  Future<bool> register(User user) async {
    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: user.email,
        password: user.password,
      );

      final fbUser = cred.user;
      if (fbUser != null) {
        await fbUser.updateDisplayName(user.name);

        final newUser = user.copyWith(id: fbUser.uid);

        // Save Firestore
        await _firestore
            .collection('users')
            .doc(fbUser.uid)
            .set(newUser.toJson());

        // Save in SQLite
        await _dbService.insertOrUpdateUser(newUser);

        // Save in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userIdKey, fbUser.uid);
        await prefs.setString(_userDataKey, jsonEncode(newUser.toJson()));

        return true;
      }
    } on fb.FirebaseAuthException catch (e) {
      print("Firebase registration failed: ${e.message}");
    }

    // SQLite fallback
    final existingUser = await _dbService.getUserByEmail(user.email);
    if (existingUser != null) return false;
    await _dbService.insertUser(user);
    return true;
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Check login state
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Get current user
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userDataKey);
    if (data != null) return User.fromJson(jsonDecode(data));

    final fbUser = _firebaseAuth.currentUser;
    if (fbUser != null) {
      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        return User.fromJson(doc.data()!);
      }
      return User(
        id: fbUser.uid,
        name: fbUser.displayName ?? 'Unknown User',
        email: fbUser.email ?? '',
        password: '',
        role: 'user',
      );
    }

    return null;
  }

  /// Update profile (Firebase + SQLite)
  Future<bool> updateUserProfile(User updatedUser) async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        await fbUser.updateDisplayName(updatedUser.name);
        await _firestore
            .collection('users')
            .doc(fbUser.uid)
            .update(updatedUser.toJson());
      }

      await _dbService.updateUser(updatedUser);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userDataKey, jsonEncode(updatedUser.toJson()));

      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  /// Change password (Firebase + SQLite)
  Future<bool> changePassword(String userId, String newPassword) async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        await fbUser.updatePassword(newPassword);
      }

      final user = await _dbService.getUserById(userId);
      if (user != null) {
        final updatedUser = user.copyWith(password: newPassword);
        await _dbService.updateUser(updatedUser);
      }

      return true;
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  /// Clear all local users
  Future<void> clearAllUsers() async {
    await _dbService.clearUsers();
  }
}
