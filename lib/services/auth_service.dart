import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get user => _auth.currentUser;

  String get userId => _auth.currentUser?.uid ?? "";

  String get userName =>
      _auth.currentUser?.email ?? "Anonymous";

  Stream<User?> get authState => _auth.authStateChanges();

  Future<void> signOut() async {
    await _auth.signOut();
  }
}