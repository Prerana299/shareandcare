import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTnpPanel extends StatefulWidget {
  const AdminTnpPanel({super.key});

  @override
  State<AdminTnpPanel> createState() => _AdminTnpPanelState();
}

class _AdminTnpPanelState extends State<AdminTnpPanel> {
  final company = TextEditingController();
  final date = TextEditingController();

  Future<void> addCompany() async {
    await FirebaseFirestore.instance.collection("companies").add({
      "name": company.text,
      "description": "TNP Company",
      "timestamp": FieldValue.serverTimestamp(),
    });

    company.clear();
  }

  Future<void> addInterview() async {
    await FirebaseFirestore.instance.collection("interviews").add({
      "company": company.text,
      "date": date.text,
    });

    date.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TNP Admin Panel")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: company,
              decoration: const InputDecoration(labelText: "Company Name"),
            ),

            TextField(
              controller: date,
              decoration: const InputDecoration(labelText: "Interview Date"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addCompany,
              child: const Text("Add Company"),
            ),

            ElevatedButton(
              onPressed: addInterview,
              child: const Text("Add Interview"),
            ),
          ],
        ),
      ),
    );
  }
}