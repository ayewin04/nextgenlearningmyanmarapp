import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  AuthService() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      
      if (doc.exists) {
        _userModel = UserModel.fromFirestore(doc);
      } else {
        // Create user document if it doesn't exist
        await _createUserDocument(uid);
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
    notifyListeners();
  }

  Future<void> _createUserDocument(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': _user?.email ?? '',
        'name': _user?.displayName ?? 'User',
        'targetLanguages': [],
        'streak': 0,
        'totalXP': 0,
        'level': 1,
        'createdAt': FieldValue.serverTimestamp(),
        'examProgress': {},
        'settings': {},
      });
      
      // Reload user data
      await _loadUserData(uid);
    } catch (e) {
      debugPrint('Error creating user document: $e');
    }
  }

  // Sign Up
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      
      // Update display name
      await userCredential.user?.updateDisplayName(name);
      
      // Create user document
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email.trim(),
        'name': name,
        'targetLanguages': [],
        'streak': 0,
        'totalXP': 0,
        'level': 1,
        'createdAt': FieldValue.serverTimestamp(),
        'examProgress': {},
        'settings': {},
      });
      
      _user = userCredential.user;
      await _loadUserData(userCredential.user!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign In
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      
      _user = userCredential.user;
      await _loadUserData(userCredential.user!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _user = null;
      _userModel = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  // Reset Password
  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Update User Profile
  Future<bool> updateUserProfile({
    String? name,
    List<String>? targetLanguages,
    Map<String, dynamic>? examProgress,
    Map<String, dynamic>? settings,
  }) async {
    if (_user == null) return false;

    try {
      Map<String, dynamic> updates = {};
      if (name != null) updates['name'] = name;
      if (targetLanguages != null) updates['targetLanguages'] = targetLanguages;
      if (examProgress != null) updates['examProgress'] = examProgress;
      if (settings != null) updates['settings'] = settings;

      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .update(updates);
      
      await _loadUserData(_user!.uid);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Update XP and Streak
  Future<void> updateXP(int points) async {
    if (_user == null || _userModel == null) return;

    try {
      int newXP = (_userModel?.totalXP ?? 0) + points;
      int newLevel = _calculateLevel(newXP);
      
      // Update streak
      bool streakUpdated = await _updateStreak();
      
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .update({
            'totalXP': newXP,
            'level': newLevel,
            'streak': streakUpdated ? (_userModel?.streak ?? 0) + 1 : (_userModel?.streak ?? 0),
          });
      
      await _loadUserData(_user!.uid);
    } catch (e) {
      debugPrint('Error updating XP: $e');
    }
  }

  int _calculateLevel(int xp) {
    // Level 1: 0-100 XP, Level 2: 100-300, Level 3: 300-600, etc.
    if (xp < 100) return 1;
    if (xp < 300) return 2;
    if (xp < 600) return 3;
    if (xp < 1000) return 4;
    if (xp < 1500) return 5;
    return 5 + ((xp - 1500) ~/ 500);
  }

  Future<bool> _updateStreak() async {
    if (_userModel == null) return false;
    
    // Check if user practiced today
    // This is simplified - you'd want to check actual practice dates
    return true;
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email already in use';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}