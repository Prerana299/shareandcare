import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../notifications/notification_screen.dart';
import '../notes/notes_screen.dart';
import '../questions/questions_screen.dart';
import '../notes/upload_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  final screens = [
    NotesScreen(),
    QuestionsScreen(),
    UploadNoteScreen(),
  ];

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  // 🔥 CHECK UNREAD NOTIFICATIONS
  Stream<bool> hasUnreadNotifications() {
    return FirebaseFirestore.instance
        .collection("notifications")
        .doc(uid)
        .collection("items")
        .where("read", isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          // 🔥 NOTIFICATION ICON WITH BADGE
          StreamBuilder<bool>(
            stream: hasUnreadNotifications(),
            builder: (context, snapshot) {
              final hasUnread = snapshot.data ?? false;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),

                  if (hasUnread)
                    const Positioned(
                      right: 8,
                      top: 8,
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      body: screens[index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.note), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.question_answer), label: "Q&A"),
          BottomNavigationBarItem(icon: Icon(Icons.upload), label: "Upload"),
        ],
      ),
    );
  }
}