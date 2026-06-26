import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Auth Screens
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

// Main Screens
import 'screens/home/home_screen.dart';
import 'screens/cycle/input_limbah_screen.dart';
import 'screens/sharing/sharing_screen.dart';
import 'screens/sharing/sharing_post_screen.dart';
// ignore: unused_import
import 'screens/sharing/edit_post_screen.dart';
import 'screens/monitoring/monitoring_screen.dart';
import 'screens/notification/notification_screen.dart';
import 'screens/education/education_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CircuFarm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2D6A2D)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const HomeScreen(),
        '/admin': (context) => const AdminDashboard(),
        '/input-limbah': (context) => const InputLimbahScreen(),
        '/sharing': (context) => const SharingScreen(),
        '/monitoring': (context) => const MonitoringScreen(),
        '/sharing-post': (context) => const SharingPostScreen(),
        '/notification': (context) => const NotificationScreen(),
        '/education': (context) => const EducationScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
