import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../tnp/admin_tnp_panel.dart';
import '../tnp/tnp_home_screen.dart';
import 'auth_gate.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();

  Future<void> login() async {
    try {
      final emailText = email.text.trim();
      final passText = pass.text.trim();

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailText,
        password: passText,
      );

      // 🔥 ADMIN CHECK FIRST
      if (emailText == "tnp@cumminscollege.in" &&
          passText == "1234567890") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TnpHomeScreen()),
        );
        return;
      }

      // 👇 NORMAL USER FLOW (IMPORTANT)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Successful")),
      );

    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login Failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Login", style: TextStyle(fontSize: 24)),

            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: "Email"),
            ),

            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: login,
              child: const Text("Login"),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                );
              },
              child: const Text("Create Account"),
            ),
          ],
        ),
      ),
    );
  }
}