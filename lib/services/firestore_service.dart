import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ✅ NOTES
  Future<void> addNote(Map<String, dynamic> data) async {
    await _db.collection("notes").add(data);
  }

  Stream<QuerySnapshot> getNotes() {
    return _db.collection("notes").snapshots();
  }

  // 🧠 QUESTIONS
  Future<void> addQuestion(Map<String, dynamic> data) async {
    await _db.collection("questions").add(data);
  }

  Stream<QuerySnapshot> getQuestions() {
    return _db.collection("questions").snapshots();
  }

  // 💬 ANSWERS
  Future<void> addAnswer(String qid, Map<String, dynamic> data) async {
    await _db
        .collection("questions")
        .doc(qid)
        .collection("answers")
        .add(data);
  }

  Stream<QuerySnapshot> getAnswers(String qid) {
    return _db
        .collection("questions")
        .doc(qid)
        .collection("answers")
        .snapshots();
  }
}