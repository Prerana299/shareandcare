import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuestionDetailScreen extends StatefulWidget {
  final String questionId;
  final String questionText;

  const QuestionDetailScreen({
    super.key,
    required this.questionId,
    required this.questionText,
  });

  @override
  State<QuestionDetailScreen> createState() =>
      _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  final TextEditingController answerController = TextEditingController();

  // 🔥 ADDED SCROLL CONTROLLER
  final ScrollController scrollController = ScrollController();

  final user = FirebaseAuth.instance.currentUser;

  String get userId => user?.uid ?? "";
  String get userName => user?.email ?? "Unknown";

  // ---------------- POST ANSWER + NOTIFICATION ----------------
  Future<void> postAnswer() async {
    if (answerController.text.trim().isEmpty) return;

    final questionRef = FirebaseFirestore.instance
        .collection("questions")
        .doc(widget.questionId);

    final questionSnap = await questionRef.get();
    if (!questionSnap.exists) return;

    final questionData = questionSnap.data() as Map<String, dynamic>;
    final questionOwnerId = questionData["userId"];

    final answerText = answerController.text.trim();

    await questionRef.collection("answers").add({
      "answer": answerText,
      "userId": userId,
      "userName": userName,
      "upvotes": 0,
      "voters": [],
      "timestamp": FieldValue.serverTimestamp(),
    });

    // 🔔 NOTIFICATION
    if (questionOwnerId != null && questionOwnerId != userId) {
      await FirebaseFirestore.instance
          .collection("notifications")
          .doc(questionOwnerId)
          .collection("items")
          .add({
        "title": "New Answer",
        "message": "$userName answered your question",
        "questionId": widget.questionId,
        "questionText": questionData["question"],
        "answerPreview": answerText,
        "read": false,
        "timestamp": FieldValue.serverTimestamp(),
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Answer posted")),
    );

    answerController.clear();

    // 🔥 AUTO SCROLL TO TOP (NEW ANSWER)
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ---------------- UPVOTE ----------------
  Future<void> upvote(String answerId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final ref = FirebaseFirestore.instance
        .collection("questions")
        .doc(widget.questionId)
        .collection("answers")
        .doc(answerId);

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data() as Map<String, dynamic>;

      final voters = List<String>.from(data["voters"] ?? []);
      final upvotes = (data["upvotes"] ?? 0) as int;

      if (voters.contains(uid)) return;

      voters.add(uid);

      tx.update(ref, {
        "upvotes": upvotes + 1,
        "voters": voters,
      });
    });
  }

  // 🔥 CLEANUP
  @override
  void dispose() {
    answerController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Question Detail")),

      body: Column(
        children: [

          // QUESTION
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("questions")
                .doc(widget.questionId)
                .snapshots(),

            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                );
              }

              final data =
              snapshot.data!.data() as Map<String, dynamic>;

              return Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data["question"] ?? "",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text("Subject: ${data["subject"] ?? ""}"),
                  ],
                ),
              );
            },
          ),

          const Divider(),

          // ANSWERS LIST (SORTED + SCROLL CONTROL)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("questions")
                  .doc(widget.questionId)
                  .collection("answers")
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // 🔥 SORT: upvotes DESC
                docs.sort((a, b) {
                  final aVotes = (a['upvotes'] ?? 0) as int;
                  final bVotes = (b['upvotes'] ?? 0) as int;
                  return bVotes.compareTo(aVotes);
                });

                return ListView.builder(
                  controller: scrollController,
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final id = doc.id;

                    return Card(
                      child: ListTile(
                        title: Text(data["answer"] ?? ""),
                        subtitle:
                        Text("By: ${data["userName"] ?? ""}"),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("${data["upvotes"] ?? 0}"),
                            IconButton(
                              icon: const Icon(Icons.thumb_up),
                              onPressed: () => upvote(id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // INPUT
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: answerController,
                    decoration: const InputDecoration(
                      hintText: "Write answer...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: postAnswer,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}