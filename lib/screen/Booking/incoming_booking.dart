import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class IncomingBookingsPage extends StatelessWidget {
  const IncomingBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Incoming Bookings')),
      backgroundColor: AppColor.bg,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('serviceCenterId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: AppTextStyle.small,
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No bookings yet'));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final id = doc.id;

              final serviceName = data['serviceName'] ?? '';
              final userEmail = data['userEmail'] ?? '';
              final status = data['status'] ?? 'pending';
              final ts = data['scheduledAt'] as Timestamp?;
              final dt = ts?.toDate();
              final dateStr = dt == null
                  ? '--'
                  : '${dt.day}/${dt.month}/${dt.year} '
                        '${dt.hour.toString().padLeft(2, '0')}:'
                        '${dt.minute.toString().padLeft(2, '0')}';

              final isPending = status == 'pending';

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 6,
                      color: Colors.black.withOpacity(0.04),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: AppTextStyle.text.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(userEmail, style: AppTextStyle.small),
                    const SizedBox(height: 4),
                    Text(dateStr, style: AppTextStyle.small),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: AppTextStyle.small.copyWith(
                            color: _statusColor(status),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ---------- ACTION BUTTONS ----------
                    if (isPending)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () =>
                                _updateStatus(context, id, 'cancelled'),
                            child: const Text(
                              'Decline',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () =>
                                _updateStatus(context, id, 'confirmed'),
                            child: const Text(
                              'Accept',
                              style: TextStyle(color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _updateStatus(
    BuildContext context,
    String bookingId,
    String newStatus,
  ) async {
    try {
      final Map<String, dynamic> update = {'status': newStatus};

      // if declined, add message for user
      if (newStatus == 'cancelled') {
        update['declineMessage'] =
            'Sorry, we are not accepting any booking today.';
      }

      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(bookingId)
          .update(update);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'confirmed' ? 'Booking accepted' : 'Booking declined',
          ),
          backgroundColor: newStatus == 'confirmed' ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange; // pending
    }
  }
}
