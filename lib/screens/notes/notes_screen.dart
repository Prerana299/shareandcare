import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final user = FirebaseAuth.instance.currentUser;
  String search = "";

  Future<void> openLink(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> deleteNote(String docId) async {
    await FirebaseFirestore.instance
        .collection("notes")
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    final userId = user?.uid ?? "";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notes"),
      ),

      body: Column(
        children: [

          // 🔥 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search notes...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  search = val.toLowerCase();
                });
              },
            ),
          ),

          // 🔥 NOTES LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("notes")
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // 🔥 FILTER SEARCH
                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final title =
                  (data['title'] ?? "").toString().toLowerCase();

                  final subject =
                  (data['subject'] ?? "").toString().toLowerCase();

                  return title.contains(search) ||
                      subject.contains(search);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No notes found"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final doc = filtered[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;

                    final isOwner =
                        (data['userId'] ?? "") == userId;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: ListTile(
                        title: Text(data['title'] ?? "No Title"),
                        subtitle: Text(data['subject'] ?? "No Subject"),

                        onTap: () {
                          openLink(data['fileUrl'] ?? "");
                        },

                        // 🔥 ONLY OWNER CAN DELETE
                        trailing: isOwner
                            ? PopupMenuButton(
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: "delete",
                              child: Text("Delete"),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == "delete") {
                              deleteNote(docId);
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