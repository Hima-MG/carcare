import 'package:carcare/screen/Auth/loginpage.dart';
import 'package:carcare/screen/Booking/booking_history.dart';
import 'package:carcare/screen/profile/serviceprofile_edit.dart';
import 'package:carcare/screen/profile/userprofile_edit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true;
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _serviceCenterData; // only if role == service_center

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final userData = userDoc.data()!;
      Map<String, dynamic>? scData;

      if (userData['role'] == 'service_center') {
        final scDoc = await _firestore
            .collection('service_centers')
            .doc(uid)
            .get();
        if (scDoc.exists) {
          scData = scDoc.data();
        }
      }

      setState(() {
        _userData = userData;
        _serviceCenterData = scData;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_userData == null) {
      return const Scaffold(body: Center(child: Text('User data not found')));
    }

    final role = _userData!['role'] ?? 'user';

    if (role == 'service_center') {
      return _buildServiceCenterProfile();
    } else {
      return _buildUserProfile();
    }
  }

  // =================== USER PROFILE UI =================== //

  Widget _buildUserProfile() {
    final name = _userData?['fullName'] ?? 'User';
    final email = _userData?['email'] ?? '';
    final phone = _userData?['phone'] ?? '';

    return Scaffold(
      backgroundColor: AppColor.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                decoration: const BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppColor.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: AppTextStyle.title.copyWith(
                        color: AppColor.white,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Premium Member', // static label for now
                      style: AppTextStyle.small.copyWith(color: AppColor.white),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Contact Information card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 8,
                        color: Colors.black.withOpacity(0.04),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Contact Information',
                            style: AppTextStyle.text.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditUserProfilePage(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColor.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Email row
                      Row(
                        children: [
                          _circleIcon(Icons.mail_outline),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Email', style: AppTextStyle.small),
                              const SizedBox(height: 2),
                              Text(email, style: AppTextStyle.text),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Phone row
                      Row(
                        children: [
                          _circleIcon(Icons.phone_outlined),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phone', style: AppTextStyle.small),
                              const SizedBox(height: 2),
                              Text(phone, style: AppTextStyle.text),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Booking history + Edit profile tiles
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _profileTile(
                      icon: Icons.calendar_today_outlined,
                      iconColor: Colors.teal,
                      title: 'Booking History',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingHistoryPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _profileTile(
                      icon: Icons.edit_outlined,
                      iconColor: Colors.purple,
                      title: 'Edit Profile',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditUserProfilePage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Logout button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: _logout,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 8,
                          color: Colors.black.withOpacity(0.03),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: AppTextStyle.text.copyWith(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SERVICE CENTER PROFILE UI ================= //

  Widget _buildServiceCenterProfile() {
    final sc = _serviceCenterData ?? {};
    final centerName = sc['name'] ?? 'Service Center';
    final address = sc['address'] ?? 'No address added';
    final phone = sc['phone'] ?? '';
    final workingHours = sc['workingHours'] ?? 'Not set';

    return Scaffold(
      backgroundColor: AppColor.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                decoration: const BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.storefront,
                        size: 40,
                        color: AppColor.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      centerName,
                      style: AppTextStyle.title.copyWith(
                        color: AppColor.white,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Service Center',
                      style: AppTextStyle.small.copyWith(color: AppColor.white),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Business Information card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 8,
                        color: Colors.black.withOpacity(0.04),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Business Information',
                            style: AppTextStyle.subtitle.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Address
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _circleIcon(Icons.location_on_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Address', style: AppTextStyle.small),
                                const SizedBox(height: 2),
                                Text(address, style: AppTextStyle.text),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      Row(
                        children: [
                          _circleIcon(Icons.phone_outlined),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phone', style: AppTextStyle.small),
                              const SizedBox(height: 2),
                              Text(phone, style: AppTextStyle.text),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Working hours
                      Row(
                        children: [
                          _circleIcon(Icons.access_time),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Working Hours', style: AppTextStyle.small),
                              const SizedBox(height: 2),
                              Text(workingHours, style: AppTextStyle.text),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Edit profile + Settings tiles
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _profileTile(
                      icon: Icons.edit_outlined,
                      iconColor: Colors.teal,
                      title: 'Edit Profile',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditServiceCenterProfilePage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _profileTile(
                      icon: Icons.settings_outlined,
                      iconColor: Colors.purple,
                      title: 'Settings',
                      onTap: () {
                        // TODO: Navigate to service center settings page
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Logout
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: _logout,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 8,
                          color: Colors.black.withOpacity(0.03),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: AppTextStyle.text.copyWith(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              // Optional small "SC Profile" pill button at bottom
              // TODO: Add any bottom button if needed (your Figma shows "SC Profile" pill)
            ],
          ),
        ),
      ),
    );
  }

  // ----------------- Reusable small widgets ----------------- //

  Widget _circleIcon(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: Colors.grey[800]),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: AppTextStyle.text),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
