import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;
  
  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign Up with Email/Password
  Future<User?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
    required String phone,
  }) async {
    try {
      print('🔵 [SIGNUP] Starting for: $email');
      
      if (email.isEmpty || !email.contains('@')) {
        throw Exception('Email tidak valid');
      }
      if (password.length < 6) {
        throw Exception('Password minimal 6 karakter');
      }

      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        print('✅ [SIGNUP] User created: ${user.uid}');
        await user.updateDisplayName(fullName);

        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': email.trim(),
          'fullName': fullName,
          'username': username,
          'phone': phone,
          'photoUrl': '',
          'bio': 'Pengguna CircuFarm yang peduli lingkungan',
          'joinDate': DateTime.now().toIso8601String(),
          'isAdmin': false,
          'dailyReminderEnabled': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        print('✅ [SIGNUP] Data saved to Firestore');
        
        final verifyUser = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        print('✅ [SIGNUP] Verification successful: ${verifyUser.user?.uid}');
        
        await _auth.signOut();
        
        return user;
      }

      print('❌ [SIGNUP] User is null after creation');
      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ [SIGNUP] Firebase Auth Error: ${e.code} - ${e.message}');
      throw Exception(_getErrorMessage(e.code, e.message));
    } catch (e) {
      print('❌ [SIGNUP] Error: $e');
      throw Exception('Terjadi kesalahan: ${e.toString()}');
    }
  }

  // Sign In with Email/Password
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('[SIGNIN] Starting for: $email');
      
      if (email.isEmpty || !email.contains('@')) {
        throw Exception('Email tidak valid');
      }
      if (password.isEmpty) {
        throw Exception('Password tidak boleh kosong');
      }

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = userCredential.user;
      
      if (user != null) {
        print('[SIGNIN] Successful: ${user.uid}');
        
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          print('⚠️ [SIGNIN] User not in Firestore, creating...');
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': email.trim(),
            'fullName': user.displayName ?? 'User',
            'username': email.split('@').first,
            'phone': '',
            'photoUrl': '',
            'bio': 'Pengguna CircuFarm',
            'joinDate': DateTime.now().toIso8601String(),
            'isAdmin': false,
            'dailyReminderEnabled': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        print('❌ [SIGNIN] User is null');
      }

      return user;
    } on FirebaseAuthException catch (e) {
      print('❌ [SIGNIN] Firebase Auth Error: ${e.code} - ${e.message}');
      throw Exception(_getErrorMessage(e.code, e.message));
    } catch (e) {
      print('❌ [SIGNIN] Error: $e');
      throw Exception('Terjadi kesalahan: ${e.toString()}');
    }
  }

  // Sign In with Google
  Future<User?> signInWithGoogle() async {
    try {
      print('[GOOGLE] Starting sign in');
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        print('[GOOGLE] User canceled');
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      User? user = userCredential.user;

      if (user != null) {
        print('✅ [GOOGLE] Auth successful: ${user.uid}');
        
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        
        if (!doc.exists) {
          print('[GOOGLE] Creating new user in Firestore');
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': user.email ?? '',
            'fullName': user.displayName ?? 'User',
            'username': user.email?.split('@').first ?? 'user',
            'phone': '',
            'photoUrl': user.photoURL ?? '',
            'bio': 'Pengguna CircuFarm yang peduli lingkungan',
            'joinDate': DateTime.now().toIso8601String(),
            'isAdmin': false,
            'dailyReminderEnabled': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          print('[GOOGLE] User exists in Firestore');
        }
        
        return user;
      }

      return null;
    } on FirebaseAuthException catch (e) {
      print('❌ [GOOGLE] Firebase Auth Error: ${e.code} - ${e.message}');
      throw Exception('Gagal login dengan Google: ${e.message}');
    } catch (e) {
      print('❌ [GOOGLE] Error: $e');
      throw Exception('Gagal login dengan Google: ${e.toString()}');
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      print('[SIGNOUT] Starting');
      await _googleSignIn.signOut();
      await _auth.signOut();
      print('[SIGNOUT] Successful');
    } catch (e) {
      print('❌ [SIGNOUT] Error: $e');
      throw Exception('Gagal logout: $e');
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      print('Getting data for user: $uid');
      
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('✅ Data found');
        return data;
      } else {
        print('User document not found, creating default...');
        
        final defaultData = {
          'uid': uid,
          'email': _auth.currentUser?.email ?? '',
          'fullName': _auth.currentUser?.displayName ?? 'User',
          'username': _auth.currentUser?.email?.split('@').first ?? 'user',
          'phone': '',
          'photoUrl': '',
          'bio': 'Pengguna CircuFarm',
          'joinDate': DateTime.now().toIso8601String(),
          'isAdmin': false,
          'dailyReminderEnabled': false,
          'createdAt': FieldValue.serverTimestamp(),
        };
        
        await _firestore.collection('users').doc(uid).set(defaultData);
        print('Default user created');
        return defaultData;
      }
    } catch (e) {
      print('[GETUSER] Error: $e');
      return null;
    }
  }

  // Check if user is admin
  Future<bool> isAdmin(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        
        bool isAdminField = data['isAdmin'] ?? false;
        String roleField = data['role'] ?? 'user';
        
        return isAdminField || roleField == 'admin';
      }
      return false;
    } catch (e) {
      print('[ISADMIN] Error: $e');
      return false;
    }
  }

  // Update user data
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      print('[UPDATE] Error: $e');
      throw Exception('Gagal update: $e');
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).delete();
        await user.delete();
      }
    } catch (e) {
      print('[DELETE] Error: $e');
      throw Exception('Gagal hapus akun: $e');
    }
  }

  String _getErrorMessage(String code, String? message) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan';
      case 'user-not-found':
        return 'Akun tidak ditemukan. Silakan daftar dulu.';
      case 'wrong-password':
        return 'Password salah';
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan';
      default:
        return message ?? 'Terjadi kesalahan: $code';
    }
  }
}
