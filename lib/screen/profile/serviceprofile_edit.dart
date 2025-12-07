import 'package:carcare/core/cloudinary_help.dart';
import 'package:carcare/screen/profile/profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';
import '../../core/app_widget.dart';

class EditServiceCenterProfilePage extends StatefulWidget {
  const EditServiceCenterProfilePage({super.key});

  @override
  State<EditServiceCenterProfilePage> createState() =>
      _EditServiceCenterProfilePageState();
}

class _EditServiceCenterProfilePageState
    extends State<EditServiceCenterProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _hoursController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _imageUrl; // shop image url
  bool _isUploadingImage = false;

  double? _lat;
  double? _lng;
  bool _isGettingLocation = false;

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadCenter();
  }

  Future<void> _pickAndUploadCenterImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked == null) return;

    setState(() => _isUploadingImage = true);

    final url = await CloudinaryHelper.uploadImage(picked);

    if (!mounted) return;
    setState(() => _isUploadingImage = false);

    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to upload image'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _imageUrl = url;
    });
  }

  Future<void> _loadCenter() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final doc = await _firestore.collection('service_centers').doc(uid).get();

    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = data['name'] ?? '';
      _addressController.text = data['address'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _hoursController.text = data['workingHours'] ?? '';

      final loc = data['location'];
      if (loc is GeoPoint) {
        _lat = loc.latitude;
        _lng = loc.longitude;
      }

      _imageUrl = data['imageUrl'] as String?;
    }

    // 🔥 Required to show UI
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _checkPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission permanently denied. Enable from settings.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final uid = _auth.currentUser!.uid;

      final Map<String, dynamic> data = {
        'name': _nameController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'workingHours': _hoursController.text.trim(),
      };

      if (_lat != null && _lng != null) {
        data['location'] = GeoPoint(_lat!, _lng!);
      }

      if (_imageUrl != null && _imageUrl!.isNotEmpty) {
        data['imageUrl'] = _imageUrl;
      }

      await _firestore
          .collection('service_centers')
          .doc(uid)
          .set(data, SetOptions(merge: true));

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update service center: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Service Center')),
      backgroundColor: AppColor.bg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Center Image', style: AppTextStyle.text),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 6,
                      color: Colors.black.withOpacity(0.04),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    if (_imageUrl != null && _imageUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _imageUrl!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: Text('No image selected')),
                      ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _isUploadingImage
                            ? null
                            : _pickAndUploadCenterImage,
                        icon: _isUploadingImage
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          _isUploadingImage ? 'Uploading...' : 'Change Image',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text('Center Name', style: AppTextStyle.text),
              const SizedBox(height: 8),
              AppWidgets.inputField(
                controller: _nameController,
                hint: 'AutoCare Pro',
                icon: Icons.storefront_outlined,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),

              Text('Address', style: AppTextStyle.text),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                    color: AppColor.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text('Phone', style: AppTextStyle.text),
              const SizedBox(height: 8),
              AppWidgets.inputField(
                controller: _phoneController,
                hint: '8536447961',
                icon: Icons.phone_outlined,
                type: TextInputType.phone,
                validator: (v) => v == null || v.trim().length < 7
                    ? 'Enter valid phone'
                    : null,
              ),
              const SizedBox(height: 20),

              Text('Working Hours', style: AppTextStyle.text),
              const SizedBox(height: 8),
              AppWidgets.inputField(
                controller: _hoursController,
                hint: 'Mon–Sun: 8:00 AM – 7:00 PM',
                icon: Icons.access_time,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),

              // ---------- LOCATION SECTION ----------
              Text('Location', style: AppTextStyle.text),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 6,
                      color: Colors.black.withOpacity(0.04),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _lat == null || _lng == null
                            ? 'No location set'
                            : 'Lat: ${_lat!.toStringAsFixed(4)}, '
                                  'Lng: ${_lng!.toStringAsFixed(4)}',
                        style: AppTextStyle.small,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        if (await _checkPermission()) {
                          _getCurrentLocation();
                        }
                      },

                      icon: _isGettingLocation
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: const Text('Use current'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              AppWidgets.primaryButton(
                text: 'Save',
                loading: _isSaving,
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
