import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import 'notification_provider.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  UserProfile? _userProfile;
  String? _userId;
  bool _isLoading = false;

  UserProfile? get userProfile => _userProfile;
  String? get userId => _userId;
  bool get isAuthenticated => _userId != null;
  bool get isLoading => _isLoading;
  String? get accountType => _userProfile?.accountType;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        _userId = user.uid;
        await _fetchUserProfile(user.uid);
        _logger.i('User authenticated: $_userId');
      } else {
        _userId = null;
        _userProfile = null;
        _logger.i('User signed out');
      }
      notifyListeners();
    });
  }

  Future<void> _fetchUserProfile(String uid) async {
    try {
      _isLoading = true;
      notifyListeners();
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userProfile = UserProfile.fromFirestore(doc);
        _logger.i('User profile fetched for $uid');
      }
    } catch (e) {
      _logger.e('Error fetching user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name, // Changed from username to name
    required String phoneNumber,
    required String address,
    required String accountType,
    bool isAdvisor = false,
    required BuildContext context,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        final fcmToken = await FirebaseMessaging.instance.getToken();

        // Create a new UserProfile with correct fields
        _userProfile = UserProfile(
          id: user.uid,
          name: name, // Use name instead of username
          email: email,
          role: accountType.toLowerCase(), // Convert to lowercase for role
          phoneNumber: phoneNumber,
          address: address,
          accountType: accountType,
          isAdvisor: isAdvisor && accountType == 'Farmer',
          fcmToken: fcmToken,
          createdAt: Timestamp.now(),
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(_userProfile!.toFirestore());
        _userId = user.uid;

        if (!context.mounted) return;
        await Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).initNotifications(user.uid);

        _logger.i('User signed up: ${user.uid}');
      }
    } catch (e) {
      _logger.e('Sign up error: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sign up failed: $e')));
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;

      if (user != null) {
        _userId = user.uid;
        await _fetchUserProfile(user.uid);

        if (!context.mounted) return;
        await Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).initNotifications(user.uid);

        _logger.i('User signed in: ${user.uid}');
      }
    } catch (e) {
      _logger.e('Sign in error: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sign in failed: $e')));
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _userId = null;
      _userProfile = null;
      _logger.i('User signed out');
      notifyListeners();
    } catch (e) {
      _logger.e('Sign out error: $e');
      rethrow;
    }
  }
}
