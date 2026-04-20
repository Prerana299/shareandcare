import 'package:cloud_firestore/cloud_firestore.dart';

class ReminderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> checkUpcomingInterviews() async {
    final now = DateTime.now();

    final snapshot = await _db.collection("interviews").get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      DateTime interviewDate = DateTime.parse(data["date"]);

      final diff = interviewDate.difference(now).inDays;

      if (diff == 2 && data["reminderSent"] != true) {
        await _sendReminder(data["company"]);
        await doc.reference.update({"reminderSent": true});
      }
    }
  }

  Future<void> _sendReminder(String company) async {
    // This connects with notification_service later
    print("Reminder: $company interview in 2 days");
  }
}