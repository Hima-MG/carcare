import 'package:carcare/core/app_color.dart';
import 'package:carcare/core/app_textstyle.dart';
import 'package:carcare/core/app_widget.dart';
import 'package:carcare/core/cloudinary_help.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddServicePage extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existingData;

  const AddServicePage({super.key, this.docId, this.existingData});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController durationController;
  late TextEditingController descriptionController;

  String? imageUrl;

  bool isSaving = false;
  bool isUploadingImage = false;

  @override
  void initState() {
    nameController = TextEditingController(text: widget.existingData?['name']);
    priceController = TextEditingController(
      text: widget.existingData?['price']?.toString() ?? "",
    );
    durationController = TextEditingController(
      text: widget.existingData?['durationMinutes']?.toString() ?? "",
    );
    descriptionController = TextEditingController(
      text: widget.existingData?['description'] ?? "",
    );

    imageUrl = widget.existingData?['imageUrl'];
    super.initState();
  }

  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    setState(() => isUploadingImage = true);

    final url = await CloudinaryHelper.uploadImage(picked);

    setState(() => isUploadingImage = false);

    if (url != null) setState(() => imageUrl = url);
  }

  Future<void> saveService() async {
    if (nameController.text.trim().isEmpty)
      return _error("Service name required");
    if (priceController.text.isEmpty) return _error("Enter price");
    if (durationController.text.isEmpty) return _error("Enter duration");

    setState(() => isSaving = true);

    final uid = _auth.currentUser!.uid;

    final data = {
      "name": nameController.text.trim(),
      "price": double.parse(priceController.text),
      "durationMinutes": int.parse(durationController.text),
      "description": descriptionController.text.trim(),
      "imageUrl": imageUrl,
      "isActive": true,

      /// 💥 ensures it appears to users
      "createdAt": FieldValue.serverTimestamp(),
    };

    final ref = _firestore
        .collection("service_centers")
        .doc(uid)
        .collection("services");

    widget.docId != null
        ? await ref.doc(widget.docId).set(data, SetOptions(merge: true))
        : await ref.add(data);

    setState(() => isSaving = false);

    Navigator.pop(context);

    /// 💥 Correct navigation
  }

  void _error(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bg,
      appBar: AppBar(
        title: Text(widget.docId == null ? "Add Service" : "Edit Service"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Service Image", style: AppTextStyle.text),
            const SizedBox(height: 8),

            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[300],
              ),
              child: imageUrl == null
                  ? const Center(child: Text("No image selected"))
                  : null,
            ),

            const SizedBox(height: 10),
            AppWidgets.primaryButton(
              text: isUploadingImage ? "Uploading..." : "Upload Image",
              onTap: isUploadingImage ? () {} : pickAndUploadImage,
            ),

            const SizedBox(height: 20),
            Text("Service Name", style: AppTextStyle.text),
            AppWidgets.inputField(
              controller: nameController,
              hint: "Full Car Wash",
              icon: Icons.car_repair,
            ),

            const SizedBox(height: 20),
            Text("Price (₹)", style: AppTextStyle.text),
            AppWidgets.inputField(
              controller: priceController,
              hint: "499",
              icon: Icons.currency_rupee,
              type: TextInputType.number,
            ),

            const SizedBox(height: 20),
            Text("Duration (Minutes)", style: AppTextStyle.text),
            AppWidgets.inputField(
              controller: durationController,
              hint: "60",
              icon: Icons.timer,
              type: TextInputType.number,
            ),

            const SizedBox(height: 20),
            Text("Description", style: AppTextStyle.text),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),

            const SizedBox(height: 30),
            AppWidgets.primaryButton(
              text: widget.docId == null ? "Add Service" : "Save Changes",
              loading: isSaving,
              onTap: saveService,
            ),
          ],
        ),
      ),
    );
  }
}
