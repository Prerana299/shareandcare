import 'package:flutter/material.dart';
import '../notes/notes_screen.dart';
import '../questions/questions_screen.dart';

class BottomNav extends StatefulWidget {
  @override
  _BottomNavState createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int index = 0;

  final screens = [
    NotesScreen(),
    QuestionsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.question_answer), label: "Q&A"),
        ],
      ),
    );
  }
}