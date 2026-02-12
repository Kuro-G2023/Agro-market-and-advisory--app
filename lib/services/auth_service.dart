import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign-in error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected sign-in error: $e');
      rethrow;
    }
  }

  Future<User?> signUp(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign-up error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected sign-up error: $e');
      rethrow;
    }
  }

  Future<void> sendSignInLinkToEmail(String email) async {
    try {
      final actionCodeSettings = ActionCodeSettings(
        url:
            'https://agro-market-and-advisory-app.firebaseapp.com/__/auth/action',
        handleCodeInApp: true,
        androidPackageName: 'com.example.agromarketAdvisoryApp',
        androidInstallApp: true,
        androidMinimumVersion: '12',
        iOSBundleId: 'com.example.agromarketAdvisoryApp',
      );
      await _auth.sendSignInLinkToEmail(
          email: email, actionCodeSettings: actionCodeSettings);
    } catch (e) {
      debugPrint('Error sending sign-in link: $e');
      rethrow;
    }
  }

  Future<User?> signInWithEmailLink(String email, String link) async {
    try {
      final result =
          await _auth.signInWithEmailLink(email: email, emailLink: link);
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Email link sign-in error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected email link sign-in error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
