import 'package:carcare/screen/Booking/incoming_booking.dart';
import 'package:carcare/screen/Service%20center/add_service.dart';
import 'package:carcare/screen/Service%20center/servicecenter_service.dart';

import 'package:carcare/screen/profile/profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class ServiceCenterDashboardPage extends StatefulWidget {
  const ServiceCenterDashboardPage({super.key});

  @override
  State<ServiceCenterDashboardPage> createState() =>
      _ServiceCenterDashboardPageState();
}

class _ServiceCenterDashboardPageState
    extends State<ServiceCenterDashboardPage> {
  int _bottomIndex = 0;
  int todayCount = 0;
  int weekCount = 0;
  bool isLoadingStats = true;

  Future<void> fetchBookingStats() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final now = DateTime.now();

    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = now.subtract(const Duration(days: 7));

    final bookingsRef = FirebaseFirestore.instance
        .collection("service_centers")
        .doc(uid)
        .collection("bookings");

    // Today bookings
    final todaySnap = await bookingsRef
        .where("date", isGreaterThanOrEqualTo: todayStart)
        .get();

    // Weekly bookings
    final weekSnap = await bookingsRef
        .where("date", isGreaterThanOrEqualTo: weekStart)
        .get();

    setState(() {
      todayCount = todaySnap.docs.length;
      weekCount = weekSnap.docs.length;
      isLoadingStats = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchBookingStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bg,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dashboard', style: AppTextStyle.title),
              const SizedBox(height: 4),
              Text('Manage your service center', style: AppTextStyle.subtitle),
              const SizedBox(height: 24),

              // Quick Stats
              Row(
                children: [
                  _statCard(
                    "Today",
                    isLoadingStats ? "..." : todayCount.toString(),
                    Icons.today,
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    "This Week",
                    isLoadingStats ? "..." : weekCount.toString(),
                    Icons.calendar_view_week,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text('Quick Actions', style: AppTextStyle.text),
              const SizedBox(height: 12),

              // ---------------- Actions ---------------- //
              _actionTile(
                icon: Icons.add_box_outlined,
                color: Colors.teal,
                title: 'Add Service',
                subtitle: 'Create a new service',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddServicePage()),
                  );
                },
              ),

              const SizedBox(height: 8),

              _actionTile(
                icon: Icons.build_circle_outlined,
                color: Colors.orange,
                title: 'Manage Services',
                subtitle: 'Edit or delete services',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ServiceCenterServicesPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),
              const SizedBox(height: 20),
              Text("Upcoming Services", style: AppTextStyle.text),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("service_centers")
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection("bookings")
                    .where("date", isGreaterThan: DateTime.now())
                    .orderBy("date")
                    .limit(5)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(10),
                      child: Text("No upcoming bookings"),
                    );
                  }

                  final bookings = snapshot.data!.docs;

                  return ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: bookings.length,
                    itemBuilder: (_, i) {
                      final data = bookings[i].data() as Map<String, dynamic>;
                      final time = (data["date"] as Timestamp).toDate();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 6,
                              color: Colors.black.withOpacity(0.05),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.car_repair,
                              color: AppColor.primary,
                              size: 26,
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['userName'] ?? "Unknown User",
                                    style: AppTextStyle.text.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    data['serviceName'] ?? "Service",
                                    style: AppTextStyle.small,
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    "${time.day}/${time.month}  •  ${time.hour}:${time.minute.toString().padLeft(2, '0')}",
                                    style: AppTextStyle.small.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                data["status"] ?? "pending",
                                style: AppTextStyle.small.copyWith(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Widgets ---------------- //

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.04)),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColor.primary.withOpacity(0.12),
              child: Icon(icon, color: AppColor.primary),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextStyle.text.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(label, style: AppTextStyle.small),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.04)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.text.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyle.small),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _bottomIndex,
      onTap: (i) {
        setState(() => _bottomIndex = i);

        if (i == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IncomingBookingsPage()),
          );
        } else if (i == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
        }
      },
      selectedItemColor: AppColor.primary,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inbox_outlined),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}
