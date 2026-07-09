import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Handles Firebase Storage uploads for the three things a hiring
/// startup actually needs to evaluate a student: CV, portfolio file
/// (optional — students can instead link an external portfolio URL),
/// and profile photo. Also used for startup logos.
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadCv({required String uid, required File file, required String fileName}) async {
    final ref = _storage.ref().child('cvs/$uid/$fileName');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<String> uploadProfilePhoto({required String uid, required File file}) async {
    final ref = _storage.ref().child('profile_photos/$uid.jpg');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<String> uploadStartupLogo({required String startupId, required File file}) async {
    final ref = _storage.ref().child('startup_logos/$startupId.jpg');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<String> uploadPortfolioFile({required String uid, required File file, required String fileName}) async {
    final ref = _storage.ref().child('portfolios/$uid/$fileName');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }
}
