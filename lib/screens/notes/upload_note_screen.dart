import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadNoteScreen extends StatefulWidget {
  @override
  State<UploadNoteScreen> createState() => _UploadNoteScreenState();
}

class _UploadNoteScreenState extends State<UploadNoteScreen> {
  final title = TextEditingController();
  final subject = TextEditingController();
  final link = TextEditingController();

  uploadNote() async {
    if (title.text.isEmpty || subject.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fill all required fields")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection("notes").add({
        "title": title.text.trim(),
        "subject": subject.text.trim(),
        "fileUrl": link.text.trim(), // 🔗 Google Drive or any link
        "timestamp": DateTime.now().millisecondsSinceEpoch,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Note Added Successfully")),
      );

      title.clear();
      subject.clear();
      link.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Upload Note"),
        leading: BackButton(), // 🔙 back button everywhere
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: subject,
              decoration: InputDecoration(labelText: "Subject"),
            ),

            TextField(
              controller: link,
              decoration: InputDecoration(
                labelText: "File Link (Google Drive / Any URL)",
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: uploadNote,
              child: Text("Add Note"),
            ),
          ],
        ),
      ),
    );
  }
}