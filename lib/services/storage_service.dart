import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFile(File file, String path) async {
    TaskSnapshot snap = await _storage.ref(path).putFile(file);
    return await snap.ref.getDownloadURL();
  }
}