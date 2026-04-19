import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ask_question_screen.dart';
import 'question_detail_screen.dart';
import 'trending_screen.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  String searchQuery = "";

  final String userId =
      FirebaseAuth.instance.currentUser?.uid ?? "";

  // ---------------- EDIT QUESTION ----------------
  Future<void> editQuestion(
      BuildContext context, String docId, String oldText) async {
    TextEditingController c =
    TextEditingController(text: oldText);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Question"),
        content: TextField(
          controller: c,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: "Update your question",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (c.text.trim().isEmpty) return;

              await FirebaseFirestore.instance
                  .collection("questions")
                  .doc(docId)
                  .update({
                "question": c.text.trim(),
              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  // ---------------- DELETE QUESTION ----------------
  Future<void> deleteQuestion(String docId) async {
    await FirebaseFirestore.instance
        .collection("questions")
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Questions"),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.trending_up),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TrendingScreen()),
              );
            },
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AskQuestionScreen()),
          );
        },
      ),

      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search question or subject...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("questions")
                  .orderBy("timestamp", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final question =
                  (data['question'] ?? "")
                      .toString()
                      .toLowerCase();

                  final subject =
                  (data['subject'] ?? "")
                      .toString()
                      .toLowerCase();

                  return question.contains(searchQuery) ||
                      subject.contains(searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No questions found"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final doc = filtered[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;

                    final isOwner =
                        (data['userId'] ?? "") == userId;
                        print("DB userId: ${data['userId']}");
                        print("APP userId: $userId");

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: ListTile(
                        title: Text(data['question'] ?? ""),
                        subtitle: Text(
                            "By: ${data['userName'] ?? 'Unknown'}"),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuestionDetailScreen(
                                questionId: docId,
                                questionText:
                                data['question'] ?? "",
                              ),
                            ),
                          );
                        },

                        // 🔥 EDIT + DELETE MENU
                        trailing: isOwner
                            ? PopupMenuButton(
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                                value: "edit",
                                child: Text("Edit")),
                            PopupMenuItem(
                                value: "delete",
                                child: Text("Delete")),
                          ],
                          onSelected: (value) {
                            if (value == "delete") {
                              deleteQuestion(docId);
                            }

                            if (value == "edit") {
                              editQuestion(
                                context,
                                docId,
                                data['question'] ?? "",
                              );
                            }
                          },
                        )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}