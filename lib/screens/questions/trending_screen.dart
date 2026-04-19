import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../questions/question_detail_screen.dart';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  List<Map<String, dynamic>> trendingAnswers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchTrending();
  }

  Future<void> fetchTrending() async {
    List<Map<String, dynamic>> allAnswers = [];

    final questionsSnap =
    await FirebaseFirestore.instance.collection("questions").get();

    for (var q in questionsSnap.docs) {
      final qData = q.data();

      final answersSnap = await FirebaseFirestore.instance
          .collection("questions")
          .doc(q.id)
          .collection("answers")
          .get();

      for (var a in answersSnap.docs) {
        final aData = a.data();

        allAnswers.add({
          "questionId": q.id,
          "question": qData["question"] ?? "",
          "answer": aData["answer"] ?? "",
          "userName": aData["userName"] ?? "",
          "upvotes": aData["upvotes"] ?? 0,
        });
      }
    }

    allAnswers.sort((a, b) => b["upvotes"].compareTo(a["upvotes"]));

    setState(() {
      trendingAnswers = allAnswers;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trending Answers")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: trendingAnswers.length,
        itemBuilder: (context, i) {
          final item = trendingAnswers[i];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(item["question"]),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text("Answer: ${item["answer"]}"),
                  const SizedBox(height: 5),
                  Text("By: ${item["userName"]}"),

                  const SizedBox(height: 5),

                  // 🔥 REPLACED FIRE WITH UPVOTE ICON
                  Row(
                    children: [
                      const Icon(Icons.thumb_up, size: 18),
                      const SizedBox(width: 4),
                      Text("${item["upvotes"]} votes"),
                    ],
                  ),
                ],
              ),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuestionDetailScreen(
                      questionId: item["questionId"],
                      questionText: item["question"],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}