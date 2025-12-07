import 'package:carcare/core/app_color.dart';
import 'package:carcare/core/app_textstyle.dart';
import 'package:carcare/core/app_widget.dart';
import 'package:carcare/screen/Booking/booking.dart';
import 'package:carcare/screen/Service%20center/sevice_detail.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'sevicecenter_model.dart';
// new page we’ll create below

class ServiceCenterDetailPage extends StatelessWidget {
  final ServiceCenter serviceCenter;

  const ServiceCenterDetailPage({super.key, required this.serviceCenter});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: AppColor.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ---------- HEADER IMAGE + BACK BUTTON ----------
              Stack(
                children: [
                  // Center image
                  Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      image:
                          (serviceCenter.imageUrl != null &&
                              serviceCenter.imageUrl!.isNotEmpty)
                          ? DecorationImage(
                              image: NetworkImage(serviceCenter.imageUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(26),
                        bottomRight: Radius.circular(26),
                      ),
                    ),
                  ),
                  // Back
                  Positioned(
                    top: 12,
                    left: 12,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ---------- CENTER CARD ----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        color: Colors.black.withOpacity(0.05),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // name
                      Text(
                        serviceCenter.name,
                        style: AppTextStyle.title.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 8),

                      // rating row
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              final filled = serviceCenter.rating >= index + 1;
                              return Icon(
                                Icons.star,
                                size: 18,
                                color: filled
                                    ? Colors.amber
                                    : Colors.grey.shade300,
                              );
                            }),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            serviceCenter.rating.toStringAsFixed(1),
                            style: AppTextStyle.text,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${serviceCenter.reviewsCount} reviews)',
                            style: AppTextStyle.small.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      const Divider(),

                      // address
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              serviceCenter.address ?? 'No address provided',
                              style: AppTextStyle.small,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // working hours
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              serviceCenter.workingHours ??
                                  'Working hours not set',
                              style: AppTextStyle.small,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // phone
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              serviceCenter.phone ?? 'No phone number',
                              style: AppTextStyle.small,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ---------- AVAILABLE SERVICES ----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Available Services', style: AppTextStyle.text),
                ),
              ),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('service_centers')
                    .doc(serviceCenter.id)
                    .collection('services')
                    .where('isActive', isEqualTo: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('No services available'),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final String name = data['name'] ?? '';
                      final double price = (data['price'] ?? 0).toDouble();
                      final int duration = (data['durationMinutes'] ?? 0)
                          .toInt();
                      final double rating = (data['rating'] ?? 4.5).toDouble();
                      final int reviewsCount = (data['reviewsCount'] ?? 0)
                          .toInt();
                      final String? imageUrl = data['imageUrl'] as String?;

                      return _ServiceCard(
                        name: name,
                        price: price,
                        duration: duration,
                        rating: rating,
                        reviewsCount: reviewsCount,
                        imageUrl: imageUrl,
                        onBook: () {
                          // Navigate to booking page (pass center + service)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookingPage(
                                serviceCenter: serviceCenter,
                                serviceId: doc.id,
                                serviceData: data,
                              ),
                            ),
                          );
                        },
                        onOpenDetails: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ServiceDetailPage(
                                serviceCenter: serviceCenter,
                                serviceId: doc.id,
                                serviceData: data,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String name;
  final double price;
  final int duration;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final VoidCallback onBook;
  final VoidCallback onOpenDetails;

  const _ServiceCard({
    required this.name,
    required this.price,
    required this.duration,
    required this.rating,
    required this.reviewsCount,
    required this.imageUrl,
    required this.onBook,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpenDetails,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(blurRadius: 8, color: Colors.black.withOpacity(0.05)),
          ],
        ),
        child: Row(
          children: [
            // Small image / icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F3FF),
                borderRadius: BorderRadius.circular(16),
                image: (imageUrl != null && imageUrl!.isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (imageUrl == null || imageUrl!.isEmpty)
                  ? const Icon(Icons.local_car_wash, color: Colors.blue)
                  : null,
            ),
            const SizedBox(width: 12),

            // Texts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyle.text.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${price.toStringAsFixed(0)}',
                    style: AppTextStyle.small.copyWith(color: Colors.green),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '$duration min',
                        style: AppTextStyle.small.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Book button
            SizedBox(
              width: 90,
              child: AppWidgets.primaryButton(text: 'Book', onTap: onBook),
            ),
          ],
        ),
      ),
    );
  }
}
