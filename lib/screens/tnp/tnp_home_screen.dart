import 'package:flutter/material.dart';
import 'company_screen.dart';
import 'application_form_screen.dart';
import 'interview_calendar_screen.dart';

class TnpHomeScreen extends StatefulWidget {
  const TnpHomeScreen({super.key});

  @override
  State<TnpHomeScreen> createState() => _TnpHomeScreenState();
}

class _TnpHomeScreenState extends State<TnpHomeScreen> {
  int index = 0;

  final screens = [
    CompanyScreen(),
    ApplicationFormScreen(),
    InterviewCalendarScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TNP Portal"),
      ),

      body: screens[index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: "Companies",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Applications",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Calendar",
          ),
        ],
      ),
    );
  }
}