import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus status = AuthStatus.unknown;
  UserProfile? profile;
  String? errorMessage;
  bool isLoading = false;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  AppAuthProvider() {
    _authSub = _authService.authStateChanges.listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    _profileSub?.cancel();
    if (user == null) {
      status = AuthStatus.signedOut;
      profile = null;
      notifyListeners();
      return;
    }
    _profileSub = _authService.profileStream(user.uid).listen((p) {
      profile = p;
      status = AuthStatus.signedIn;
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authService.signIn(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _friendlyError(e.code);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authService.signUp(name: name, email: email, password: password, role: role);
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _friendlyError(e.code);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<({bool success, bool isNewUser, bool canceled})> signInWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final credential = await _authService.signInWithGoogle();
      final isNewUser = credential.additionalUserInfo?.isNewUser ?? false;
      return (success: true, isNewUser: isNewUser, canceled: false);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'sign_in_canceled') {
        return (success: false, isNewUser: false, canceled: true);
      }
      errorMessage = _friendlyError(e.code);
      return (success: false, isNewUser: false, canceled: false);
    } catch (e) {
      errorMessage = 'Google sign-in failed. Try again.';
      return (success: false, isNewUser: false, canceled: false);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> completeGoogleSignUp(UserRole role) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authService.completeGoogleProfile(role: role);
      return true;
    } catch (e) {
      errorMessage = 'Could not finish setting up your account. Try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _authService.signOut();

  Future<void> resetPassword(String email) => _authService.sendPasswordReset(email);

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'weak-password':
        return 'Choose a stronger password (6+ characters).';
      case 'invalid-email':
        return 'That email address looks invalid.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
