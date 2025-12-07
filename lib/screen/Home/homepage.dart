import 'package:carcare/core/app_widget.dart';

import 'package:carcare/screen/Booking/booking_history.dart';
import 'package:carcare/screen/Service%20center/service_detail.dart';
import 'package:carcare/screen/Service%20center/sevicecenter_model.dart';
import 'package:carcare/screen/profile/profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final ll.Distance _distance = const ll.Distance();

  String userName = '';
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  bool _isLoadingCenters = true;

  List<ServiceCenter> _centers = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
    _initLocationAndCenters();
  }

  Future<void> _loadUser() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      setState(() {
        userName = (doc.data()!['fullName'] ?? '').toString();
      });
    }
  }

  Future<void> _initLocationAndCenters() async {
    try {
      _currentPosition = await _determinePosition();
      setState(() => _isLoadingLocation = false);
      await _fetchServiceCenters();
    } catch (_) {
      setState(() => _isLoadingLocation = false);
      await _fetchServiceCenters(); // still show centers without distance
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> _fetchServiceCenters() async {
    setState(() => _isLoadingCenters = true);

    try {
      final snapshot = await _firestore.collection('service_centers').get();
      final centers = snapshot.docs
          .map((d) => ServiceCenter.fromDoc(d))
          .toList();

      if (_currentPosition != null) {
        centers.sort((a, b) {
          final da = _distanceTo(a) ?? 0;
          final db = _distanceTo(b) ?? 0;
          return da.compareTo(db);
        });
      }

      if (!mounted) return;
      setState(() {
        _centers = centers;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load service centers: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingCenters = false);
      }
    }
  }

  double? _distanceTo(ServiceCenter center) {
    if (_currentPosition == null || center.lat == null || center.lng == null) {
      return null;
    }

    final km = _distance.as(
      ll.LengthUnit.Kilometer,
      ll.LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      ll.LatLng(center.lat!, center.lng!),
    );

    return km.toDouble();
  }

  // ---------------- UI ---------------- //

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bg,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _initLocationAndCenters,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSearch(),
                const SizedBox(height: 24),
                _buildServicesRow(),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('Nearby Centers', style: AppTextStyle.text),
                ),
                const SizedBox(height: 12),
                _buildCentersList(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      // 🔴 remove height: 100,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      decoration: const BoxDecoration(
        color: AppColor.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min, // 👈 important for Column
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Welcome back,',
                    style: AppTextStyle.small.copyWith(
                      color: AppColor.white.withOpacity(0.9),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userName.isEmpty ? 'User' : userName,
                  maxLines: 1, // 👈 avoid wrapping
                  overflow: TextOverflow.ellipsis, // 👈 long names are trimmed
                  style: AppTextStyle.title.copyWith(color: AppColor.white),
                ),
              ],
            ),
          ),
          const CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: AppColor.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search services...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildServicesRow() {
    Widget serviceCard(IconData icon, String label, Color bg) {
      return Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.04)),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: bg.withOpacity(0.2),
              child: Icon(icon, color: bg),
            ),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyle.small),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Our Services', style: AppTextStyle.text),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                serviceCard(Icons.local_car_wash, 'Car Wash', Colors.blue),
                const SizedBox(width: 30),
                serviceCard(Icons.build, 'Oil Change', Colors.orange),
                const SizedBox(width: 30),
                serviceCard(Icons.car_repair, 'Repair', Colors.purple),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCentersList() {
    if (_isLoadingCenters) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_centers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No service centers found')),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _centers.length,
      itemBuilder: (context, index) {
        final c = _centers[index];
        final dist = _distanceTo(c);
        final distText = dist == null
            ? '-- km'
            : '${dist.toStringAsFixed(1)} km';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.04)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.name,
                      style: AppTextStyle.text.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0FFF1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.teal),
                        const SizedBox(width: 4),
                        Text(
                          c.rating.toStringAsFixed(1),
                          style: AppTextStyle.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(distText, style: AppTextStyle.small),
                ],
              ),
              const SizedBox(height: 4),
              Text('${c.reviewsCount} reviews', style: AppTextStyle.small),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 100,
                  child: AppWidgets.primaryButton(
                    text: 'Book',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ServiceCenterDetailPage(serviceCenter: c),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int _bottomIndex = 0; // add this at top inside _HomePageState

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _bottomIndex,
      onTap: (i) {
        setState(() => _bottomIndex = i);

        if (i == 0) {
        } else if (i == 1) {
          // BOOKINGS PAGE
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BookingHistoryPage()),
          );
        } else if (i == 2) {
          // PROFILE PAGE
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfilePage()),
          );
        }
      },
      selectedItemColor: AppColor.primary,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today),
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
