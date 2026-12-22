import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists && doc.data() != null && mounted) {
          final data = doc.data()!;
          final role = data['role'] ?? 'user';
          final status = data['status'] ?? 'pending';

          if (kIsWeb && role == 'admin') {
            Navigator.pushReplacementNamed(context, '/admin_dashboard');
            return;
          } else if (!kIsWeb && role == 'security') {
            Navigator.pushReplacementNamed(context, '/security_dashboard');
            return;
          } else if (!kIsWeb && role == 'user' && status == 'approved') {
            Navigator.pushReplacementNamed(context, '/user_dashboard');
            return;
          } else {
            // Wrong platform for this saved session -> sign out
            await FirebaseAuth.instance.signOut();
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    if (kIsWeb) {
      // Web goes directly to Administrator Login
      Navigator.pushReplacementNamed(
        context,
        '/login',
        arguments: 'Administrator',
      );
    } else {
      // Mobile App goes to User / Security selection
      Navigator.pushReplacementNamed(context, '/role');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF42A5F5)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_parking,
                  size: 70,
                  color: Color(0xFF1A237E),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'OKU PARKING',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kIsWeb ? 'Administrator Web Portal' : 'Validation System',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}