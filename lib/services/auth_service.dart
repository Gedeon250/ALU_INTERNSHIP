import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../models/startup.dart';
import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signIn({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    await credential.user!.updateDisplayName(name);
    return _createProfile(uid: uid, name: name, email: email, role: role);
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return _auth.signInWithPopup(GoogleAuthProvider());
    }
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(code: 'sign_in_canceled', message: 'Google sign-in was canceled.');
    }
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<UserProfile> completeGoogleProfile({required UserRole role}) async {
    final user = _auth.currentUser!;
    return _createProfile(
      uid: user.uid,
      name: user.displayName ?? 'ALU User',
      email: user.email ?? '',
      role: role,
      photoUrl: user.photoURL,
    );
  }

  Future<UserProfile> _createProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
    String? photoUrl,
  }) async {
    final profile = UserProfile(
      uid: uid,
      name: name,
      email: email,
      photoUrl: photoUrl,
      role: role,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(uid).set(profile.toMap());

    if (role == UserRole.startup) {
      final startup = Startup(
        id: uid,
        ownerUid: uid,
        name: name,
        description: '',
        sector: '',
        location: '',
      );
      await _db.collection('startups').doc(uid).set(startup.toMap());
    }

    return profile;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<UserProfile?> fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(uid, doc.data()!);
  }

  Stream<UserProfile?> profileStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (doc) => doc.exists ? UserProfile.fromMap(uid, doc.data()!) : null,
        );
  }
}
