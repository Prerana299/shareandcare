import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InterviewCalendarScreen extends StatelessWidget {
  const InterviewCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Interview Calendar")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("interviews")
            .orderBy("date")
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  title: Text(data["company"] ?? ""),
                  subtitle: Text("Date: ${data["date"]}"),
                  leading: const Icon(Icons.event),
                ),
              );
            },
          );
        },
      ),
    );
  }
}