import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
    String? questionId,
  }) async {
    await _db
        .collection("notifications")
        .doc(userId)
        .collection("items")
        .add({
      "title": title,
      "message": message,
      "questionId": questionId,
      "read": false,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }
}