// lib/features/auth/register_screen.dart

import 'package:carcare/core/app_widget.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_color.dart';
import '../../core/app_textstyle.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordObscure = true;
  bool _isLoading = false;

  String selectedRole = "user"; // default role

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : AppColor.primary,
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    try {
      // Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Firestore Save with Role
      await _firestore.collection('users').doc(uid).set({
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': selectedRole,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _showSnack('Account created successfully!');
      if (!mounted) return;

      // Redirect Based on Role
      // later we will create separate dashboards
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String msg = 'Registration failed';
      if (e.code == 'email-already-in-use') msg = 'Email already exists';
      _showSnack(msg, error: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget roleOption({
    required String role,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    bool isSelected = selectedRole == role;

    return GestureDetector(
      onTap: () => setState(() => selectedRole = role),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: AppColor.white,
          border: Border.all(
            color: isSelected ? AppColor.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(0.05)),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.primary, size: 28),
            const SizedBox(width: 14),
            Column(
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
            const Spacer(),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppColor.primary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text("Create Account", style: AppTextStyle.title),
              const SizedBox(height: 4),
              Text("Sign up to get started", style: AppTextStyle.subtitle),
              const SizedBox(height: 30),

              // ------------------ ROLE SELECTION ------------------ //
              Text("Select Role", style: AppTextStyle.text),
              const SizedBox(height: 12),

              roleOption(
                role: "user",
                icon: Icons.person_outline,
                title: "User",
                subtitle: "Book car service",
              ),

              const SizedBox(height: 14),

              roleOption(
                role: "service_center",
                icon: Icons.storefront_outlined,
                title: "Service Center",
                subtitle: "Manage your service center",
              ),

              const SizedBox(height: 30),

              // ------------------ FORM ------------------ //
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Full Name", style: AppTextStyle.text),
                    const SizedBox(height: 8),
                    AppWidgets.inputField(
                      controller: _fullNameController,
                      hint: "Full Name",
                      icon: Icons.person_outline,
                      validator: (value) =>
                          value!.isEmpty ? "Full name required" : null,
                    ),
                    const SizedBox(height: 20),

                    Text("Email", style: AppTextStyle.text),
                    const SizedBox(height: 8),
                    AppWidgets.inputField(
                      controller: _emailController,
                      hint: "your.email@example.com",
                      icon: Icons.email_outlined,
                      validator: (value) =>
                          !value!.contains("@") ? "Enter valid email" : null,
                    ),
                    const SizedBox(height: 20),

                    Text("Phone Number", style: AppTextStyle.text),
                    const SizedBox(height: 8),
                    AppWidgets.inputField(
                      controller: _phoneController,
                      hint: "phone",
                      icon: Icons.phone_outlined,
                      validator: (value) =>
                          value!.length < 10 ? "Enter valid phone" : null,
                    ),
                    const SizedBox(height: 20),

                    Text("Password", style: AppTextStyle.text),
                    const SizedBox(height: 8),
                    AppWidgets.inputField(
                      controller: _passwordController,
                      hint: "Create a password",
                      icon: Icons.lock_outline,
                      isPassword: true,
                      obscure: _isPasswordObscure,
                      onToggle: () => setState(
                        () => _isPasswordObscure = !_isPasswordObscure,
                      ),
                      validator: (v) =>
                          v!.length < 6 ? "Minimum 6 characters" : null,
                    ),

                    const SizedBox(height: 28),

                    AppWidgets.primaryButton(
                      text: "Sign Up",
                      loading: _isLoading,
                      onTap: _register,
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account? "),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            "Login",
                            style: TextStyle(
                              color: AppColor.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
