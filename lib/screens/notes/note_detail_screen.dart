import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class NoteDetailScreen extends StatelessWidget {
  final String title;
  final String url;

  NoteDetailScreen({required this.title, required this.url});

  openFile() async {
    await launchUrl(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ElevatedButton(
          onPressed: openFile,
          child: Text("Open Note"),
        ),
      ),
    );
  }
}