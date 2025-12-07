import 'package:carcare/screen/Home/homepage.dart';
import 'package:carcare/screen/Home/servicecente_home.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RoleBasedHome extends StatelessWidget {
  const RoleBasedHome({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final uid = auth.currentUser?.uid;

    if (uid == null) {
      // Not logged in – go back to login
      // TODO: Navigator.pushReplacementNamed(context, '/login');
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }

    return FutureBuilder<DocumentSnapshot>(
      future: firestore.collection('users').doc(uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('User document not found')),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final role = (data['role'] ?? 'user') as String;

        if (role == 'service_center') {
          return const ServiceCenterDashboardPage();
        } else {
          return const UserHomePage(); // same UI you already built earlier
        }
      },
    );
  }
}
