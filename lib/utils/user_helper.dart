import 'package:firebase_auth/firebase_auth.dart';

class UserHelper {
  static String? get userId => FirebaseAuth.instance.currentUser?.uid;
  static String? get userEmail => FirebaseAuth.instance.currentUser?.email;
  static bool get isLoggedIn => FirebaseAuth.instance.currentUser != null;
  static String get userIdOrEmpty => FirebaseAuth.instance.currentUser?.uid ?? '';
  
  static String get userIdRequired {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw Exception('User belum login');
    }
    return uid;
  }
}