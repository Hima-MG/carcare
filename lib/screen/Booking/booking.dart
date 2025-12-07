import 'package:carcare/core/app_widget.dart';
import 'package:carcare/screen/Home/homepage.dart';
import 'package:carcare/screen/Service%20center/sevicecenter_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class BookingPage extends StatefulWidget {
  final ServiceCenter serviceCenter;
  final String serviceId;
  final Map<String, dynamic> serviceData;

  const BookingPage({
    super.key,
    required this.serviceCenter,
    required this.serviceId,
    required this.serviceData,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  late Razorpay _razorpay;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  String _paymentMethod = 'cash'; // 'cash' or 'upi'
  final carModelController = TextEditingController();
  final carNumberController = TextEditingController();
  bool pickupRequired = false;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _paymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _paymentFailed);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _externalWallet);
  }

  // ---------------- Razorpay open ----------------
  void _openPayment(double amount) {
    debugPrint('Opening Razorpay with amount: $amount');

    var options = {
      'key': 'rzp_test_1DP5mmOlF5G5ag', // use your test key here
      'amount': (amount * 100).toInt(), // in paise
      'name': widget.serviceCenter.name,
      'description': widget.serviceData['name'] ?? 'Service Payment',
      'prefill': {
        'contact': '9876543210',
        'email': _auth.currentUser?.email ?? 'test@example.com',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay open error: $e');
      Fluttertoast.showToast(msg: "Payment open failed");
    }
  }

  // ---------------- Razorpay callbacks ----------------
  void _paymentSuccess(PaymentSuccessResponse response) async {
    debugPrint('Payment success: ${response.paymentId}');
    Fluttertoast.showToast(msg: "Payment Success ✔");
    await _saveBooking(paymentStatus: "paid", txnId: response.paymentId);
  }

  void _paymentFailed(PaymentFailureResponse response) {
    debugPrint('Payment failed: ${response.code}  ${response.message}');
    Fluttertoast.showToast(msg: "Payment Failed ❌");
  }

  void _externalWallet(ExternalWalletResponse response) {
    debugPrint('External wallet: ${response.walletName}');
    Fluttertoast.showToast(msg: "Wallet Selected: ${response.walletName}");
  }

  // ---------------- Save booking in Firestore ----------------
  Future<void> _saveBooking({
    required String paymentStatus,
    String? txnId,
  }) async {
    setState(() => _isSaving = true);

    final user = _auth.currentUser;
    if (user == null) {
      Fluttertoast.showToast(msg: "Not logged in");
      setState(() => _isSaving = false);
      return;
    }

    final scheduledDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    await _firestore.collection('bookings').add({
      'userId': user.uid,
      'userEmail': user.email,
      'serviceCenterId': widget.serviceCenter.id,
      'serviceCenterName': widget.serviceCenter.name,
      'serviceId': widget.serviceId,
      'serviceName': widget.serviceData['name'],
      'price': widget.serviceData['price'],
      'scheduledAt': Timestamp.fromDate(scheduledDateTime),
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
      'paymentMethod': _paymentMethod,
      'paymentStatus': paymentStatus,
      'txnId': txnId ?? "",
      'carModel': carModelController.text.trim(),
      'vehicleNumber': carNumberController.text.trim(),
      'pickupRequired': pickupRequired,
    });

    setState(() => _isSaving = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UserHomePage()),
    );
  }

  // ---------------- Confirm button ----------------
  Future<void> _confirmBooking() async {
    if (_selectedDate == null || _selectedTime == null) {
      Fluttertoast.showToast(msg: "Select Date & Time");
      return;
    }

    // parse price safely
    final rawPrice = widget.serviceData['price'];
    final price = (rawPrice is num)
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice.toString()) ?? 0;

    if (price <= 0) {
      Fluttertoast.showToast(msg: "Invalid price for payment");
      return;
    }

    debugPrint('Confirm booking, method: $_paymentMethod, price: $price');

    if (_paymentMethod == "cash") {
      await _saveBooking(paymentStatus: "unpaid");
    } else {
      _openPayment(price);
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    carModelController.dispose();
    carNumberController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final rawPrice = widget.serviceData['price'];
    final price = (rawPrice is num)
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice.toString()) ?? 0;

    return Scaffold(
      backgroundColor: AppColor.bg,
      appBar: AppBar(title: const Text("Booking")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.serviceCenter.name, style: AppTextStyle.title),
            Text(widget.serviceCenter.address ?? "", style: AppTextStyle.small),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.serviceData['name'] ?? '',
                    style: AppTextStyle.text,
                  ),
                  Text(
                    "₹$price  •  ${widget.serviceData['durationMinutes']} min",
                    style: AppTextStyle.small,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text("Select Date & Time", style: AppTextStyle.text),

            Row(
              children: [
                Expanded(
                  child: _pickerBox(
                    "Select Date",
                    _selectedDate == null
                        ? ""
                        : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                    _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _pickerBox(
                    "Time",
                    _selectedTime == null ? "" : _selectedTime!.format(context),
                    _pickTime,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Text("Car Details", style: AppTextStyle.text),
            AppWidgets.inputField(
              controller: carModelController,
              hint: "i20 / Swift",
              icon: Icons.car_crash,
            ),
            const SizedBox(height: 12),
            AppWidgets.inputField(
              controller: carNumberController,
              hint: "KL-07-XX-0000",
              icon: Icons.numbers,
            ),

            CheckboxListTile(
              value: pickupRequired,
              title: const Text("Pickup Required"),
              onChanged: (v) => setState(() => pickupRequired = v ?? false),
            ),

            const SizedBox(height: 20),
            Text("Payment Method", style: AppTextStyle.text),

            RadioListTile(
              value: "cash",
              groupValue: _paymentMethod,
              title: const Text("Cash Payment"),
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            RadioListTile(
              value: "upi",
              groupValue: _paymentMethod,
              title: const Text("UPI Online Payment"),
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),

            const SizedBox(height: 20),
            AppWidgets.primaryButton(
              text: _paymentMethod == "upi"
                  ? "Pay & Confirm"
                  : "Confirm Booking",
              loading: _isSaving,
              onTap: _confirmBooking,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickerBox(String title, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(title.contains("Date") ? Icons.date_range : Icons.access_time),
            const SizedBox(width: 8),
            Text(value.isEmpty ? title : value, style: AppTextStyle.text),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: now,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }
}
