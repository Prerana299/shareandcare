import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/questions/question_detail_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<QuerySnapshot> getNotifications() {
    return FirebaseFirestore.instance
        .collection("notifications")
        .doc(uid)
        .collection("items")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  Future<void> markAsRead(String id) async {
    await FirebaseFirestore.instance
        .collection("notifications")
        .doc(uid)
        .collection("items")
        .doc(id)
        .update({"read": true});
  }

  Future<void> deleteNotification(String id) async {
    await FirebaseFirestore.instance
        .collection("notifications")
        .doc(uid)
        .collection("items")
        .doc(id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: getNotifications(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No notifications"),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data() as Map<String, dynamic>;
              final id = doc.id;

              final isRead = data["read"] ?? false;

              return Card(
                color: isRead ? Colors.white : Colors.blue.shade50,
                child: ListTile(
                  title: Text(data["title"] ?? ""),
                  subtitle: Text(data["message"] ?? ""),

                  trailing: PopupMenuButton(
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == "delete") {
                        deleteNotification(id);
                      }
                    },
                  ),

                  onTap: () async {
                    await markAsRead(id);

                    final questionId = data["questionId"];

                    if (questionId != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuestionDetailScreen(
                            questionId: questionId,
                            questionText:
                            data["questionText"] ?? "Question",
                          ),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}