import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AskQuestionScreen extends StatefulWidget {
  const AskQuestionScreen({super.key});

  @override
  State<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends State<AskQuestionScreen> {
  final TextEditingController questionController = TextEditingController();
  final TextEditingController subjectController = TextEditingController();

  final user = FirebaseAuth.instance.currentUser;

  // ---------------- POST QUESTION ----------------
  Future<void> postQuestion() async {
    if (questionController.text.trim().isEmpty) return;

    await FirebaseFirestore.instance.collection("questions").add({
      "question": questionController.text.trim(),
      "subject": subjectController.text.trim(),

      // ✅ FIXED (THIS WAS MISSING EARLIER)
      "userId": user?.uid,
      "userName": user?.email ?? "Unknown",

      "timestamp": FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ask Question"),
        leading: const BackButton(),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // QUESTION FIELD
            TextField(
              controller: questionController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "Enter your question here...",
                labelText: "Question",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // SUBJECT FIELD
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                hintText: "e.g. DBMS, OS, DSA",
                labelText: "Subject / Topic",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // POST BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: postQuestion,
                child: const Text("Post Question"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}