import 'package:carcare/core/app_color.dart';
import 'package:carcare/core/app_textstyle.dart';
import 'package:carcare/core/app_widget.dart';
import 'package:carcare/screen/Booking/booking.dart';
import 'package:flutter/material.dart';

import 'sevicecenter_model.dart';

class ServiceDetailPage extends StatelessWidget {
  final ServiceCenter serviceCenter;
  final String serviceId;
  final Map<String, dynamic> serviceData;

  const ServiceDetailPage({
    super.key,
    required this.serviceCenter,
    required this.serviceId,
    required this.serviceData,
  });

  @override
  Widget build(BuildContext context) {
    final String name = serviceData['name'] ?? '';
    final double price = (serviceData['price'] ?? 0).toDouble();
    final int duration = (serviceData['durationMinutes'] ?? 0).toInt();
    final double rating = (serviceData['rating'] ?? 4.5).toDouble();
    final int reviewsCount = (serviceData['reviewsCount'] ?? 0).toInt();
    final String description =
        serviceData['description'] ?? 'No description provided.';
    final String? imageUrl = serviceData['imageUrl'] as String?;

    return Scaffold(
      backgroundColor: AppColor.bg,
      appBar: AppBar(
        backgroundColor: AppColor.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('Service Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top image / icon card
            Container(
              width: double.infinity,
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F3FF),
                borderRadius: BorderRadius.circular(24),
                image: (imageUrl != null && imageUrl.isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (imageUrl == null || imageUrl.isEmpty)
                  ? const Center(
                      child: Icon(
                        Icons.directions_car_rounded,
                        size: 64,
                        color: AppColor.primary,
                      ),
                    )
                  : null,
            ),

            const SizedBox(height: 20),

            // Title + rating
            Text(name, style: AppTextStyle.title.copyWith(fontSize: 22)),
            const SizedBox(height: 8),
            Row(
              children: [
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
                        rating.toStringAsFixed(1),
                        style: AppTextStyle.small,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '($reviewsCount reviews)',
                  style: AppTextStyle.small.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Duration
            Row(
              children: [
                const Icon(Icons.access_time, size: 18),
                const SizedBox(width: 8),
                Text('Duration: $duration minutes', style: AppTextStyle.small),
              ],
            ),

            const SizedBox(height: 20),

            // Description
            Text(
              'Description',
              style: AppTextStyle.text.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(description, style: AppTextStyle.small.copyWith(height: 1.4)),

            const SizedBox(height: 24),

            // Price + book button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black.withOpacity(0.04),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price',
                          style: AppTextStyle.small.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${price.toStringAsFixed(0)}',
                          style: AppTextStyle.text.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: AppWidgets.primaryButton(
                      text: 'Book Now',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingPage(
                              serviceCenter: serviceCenter,
                              serviceId: serviceId,
                              serviceData: serviceData,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
