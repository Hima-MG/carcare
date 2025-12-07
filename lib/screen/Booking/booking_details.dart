import 'package:carcare/core/app_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class BookingDetailPage extends StatefulWidget {
  final String bookingId;
  final Map<String, dynamic> bookingData;

  const BookingDetailPage({
    super.key,
    required this.bookingId,
    required this.bookingData,
  });

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  bool _isUpdating = false;

  Map<String, dynamic> get data => widget.bookingData;

  String get status => (data['status'] ?? 'pending') as String;

  @override
  Widget build(BuildContext context) {
    final centerName = data['serviceCenterName'] ?? '';
    final serviceName = data['serviceName'] ?? '';
    final userEmail = data['userEmail'] ?? '';
    final price = (data['price'] ?? 0).toDouble();
    final paymentMethod = data['paymentMethod'] ?? 'cash';
    final paymentStatus = data['paymentStatus'] ?? 'unpaid';

    final ts = data['scheduledAt'] as Timestamp?;
    final dt = ts?.toDate();
    final dateStr = dt == null
        ? '--'
        : '${dt.day}/${dt.month}/${dt.year} '
              '${dt.hour.toString().padLeft(2, '0')}:'
              '${dt.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      backgroundColor: AppColor.bg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(centerName, style: AppTextStyle.title.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              serviceName,
              style: AppTextStyle.text.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('₹${price.toStringAsFixed(0)}', style: AppTextStyle.small),
            const SizedBox(height: 16),

            _infoRow('Customer', userEmail),
            _infoRow('Scheduled At', dateStr),
            _infoRow('Payment Method', paymentMethod),
            _infoRow('Payment Status', paymentStatus),
            const SizedBox(height: 8),
            _infoRow(
              'Status',
              status.toUpperCase(),
              color: _statusColor(status),
            ),

            const SizedBox(height: 24),
            Text('Actions', style: AppTextStyle.text),
            const SizedBox(height: 8),

            if (status == 'pending') ...[
              AppWidgets.primaryButton(
                text: 'Confirm Booking',
                loading: _isUpdating,
                onTap: () => _updateStatus('confirmed'),
              ),
              const SizedBox(height: 12),
              _secondaryButton(
                text: 'Cancel Booking',
                color: Colors.red,
                onTap: () => _updateStatus('cancelled'),
              ),
            ] else if (status == 'confirmed') ...[
              AppWidgets.primaryButton(
                text: 'Mark as Completed',
                loading: _isUpdating,
                onTap: () => _updateStatus('completed'),
              ),
              const SizedBox(height: 12),
              _secondaryButton(
                text: 'Cancel Booking',
                color: Colors.red,
                onTap: () => _updateStatus('cancelled'),
              ),
            ] else ...[
              Text(
                'No further actions available for this booking.',
                style: AppTextStyle.small,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: AppTextStyle.small.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.text.copyWith(
                color: color ?? AppColor.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _secondaryButton({
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: _isUpdating ? null : onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color),
        ),
        child: Text(text, style: AppTextStyle.text.copyWith(color: color)),
      ),
    );
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isUpdating = true);
    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(widget.bookingId)
          .update({'status': newStatus});

      setState(() {
        widget.bookingData['status'] = newStatus;
        _isUpdating = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $newStatus'),
          backgroundColor: AppColor.primary,
        ),
      );
    } catch (_) {
      setState(() => _isUpdating = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update status'),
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
