import 'package:cloud_firestore/cloud_firestore.dart';

class TnpService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add Company
  Future<void> addCompany(Map<String, dynamic> data) async {
    await _db.collection("companies").add({
      ...data,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  // Get Companies Stream
  Stream<QuerySnapshot> getCompanies() {
    return _db.collection("companies").snapshots();
  }

  // Add Interview
  Future<void> addInterview(Map<String, dynamic> data) async {
    await _db.collection("interviews").add({
      ...data,
    });
  }
}