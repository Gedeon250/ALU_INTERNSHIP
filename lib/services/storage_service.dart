import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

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
