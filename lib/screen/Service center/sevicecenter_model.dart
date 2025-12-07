// lib/screen/Service center/sevicecenter_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceCenter {
  final String id;
  final String name;
  final double rating;
  final int reviewsCount;
  final double? lat;
  final double? lng;
  final String? address;
  final String? phone;
  final String? workingHours;
  final String? imageUrl; // 👈 for header photo

  ServiceCenter({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewsCount,
    this.lat,
    this.lng,
    this.address,
    this.phone,
    this.workingHours,
    this.imageUrl,
  });

  factory ServiceCenter.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    GeoPoint? loc;
    if (data['location'] is GeoPoint) {
      loc = data['location'] as GeoPoint;
    }

    return ServiceCenter(
      id: doc.id,
      name: data['name'] ?? '',
      rating: (data['rating'] ?? 4.5).toDouble(),
      reviewsCount: (data['reviewsCount'] ?? 0).toInt(),
      lat: loc?.latitude,
      lng: loc?.longitude,
      address: data['address'] as String?,
      phone: data['phone'] as String?,
      workingHours: data['workingHours'] as String?,
      imageUrl: data['imageUrl'] as String?, // 👈 read from Firestore
    );
  }
}
