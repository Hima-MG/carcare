import 'dart:async';

import 'package:carcare/screen/Auth/loginpage.dart';
import 'package:carcare/screen/Home/rolebased_rotes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _decideNext();
  }

  Future<void> _decideNext() async {
    // Optional: small delay so splash is visible
    await Future.delayed(const Duration(seconds: 4));

    final user = _auth.currentUser;

    if (!mounted) return;

    if (user == null) {
      // New / logged-out user → Login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } else {
      // Already logged in → Home (role-based)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => RoleBasedHome()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Your logo can go here
            const Icon(Icons.car_repair, size: 80, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              'CarCare',
              style: AppTextStyle.title.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'CarCare — Because your car deserves better.',
              textAlign: TextAlign.center,
              style: AppTextStyle.small.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
