import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/startup.dart';
import '../models/user_profile.dart';

/// Wraps FirebaseAuth + the users/{uid} Firestore document.
/// Keeping auth and profile creation together avoids a half-created
/// account (auth user with no Firestore doc) if signup is interrupted.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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

    final profile = UserProfile(
      uid: uid,
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(uid).set(profile.toMap());

    // Startup accounts get a matching startups/{uid} doc immediately so
    // opportunity posting has a verification status to read from — the
    // doc ID is the owner's uid, same convention post_opportunity_screen
    // already assumes via `profile.startupId ?? profile.uid`.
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

  Future<void> signOut() => _auth.signOut();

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
