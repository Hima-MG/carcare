import 'package:flutter/material.dart';
import 'app_color.dart';
import 'app_textstyle.dart';

class AppWidgets {
  // ------------------ Input Field ------------------ //
  static Widget inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType type = TextInputType.emailAddress,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      keyboardType: type,
      style: AppTextStyle.text.copyWith(color: AppColor.textDark),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColor.primary),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: AppColor.textLight,
                ),
                onPressed: onToggle,
              )
            : null,
        hintText: hint,
        hintStyle: AppTextStyle.small.copyWith(color: AppColor.textLight),
        filled: true,
        fillColor: AppColor.card, // nice white card background
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColor.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColor.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColor.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.4),
        ),
        errorStyle: AppTextStyle.small.copyWith(color: Colors.red),
      ),
    );
  }

  // ------------------ Primary Button ------------------ //
  static Widget primaryButton({
    required String text,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return SizedBox(
      height: 50,
      child: Material(
        color: loading ? AppColor.border : AppColor.primary,
        borderRadius: BorderRadius.circular(14),
        elevation: loading ? 0 : 2,
        child: InkWell(
          onTap: loading ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColor.white,
                    ),
                  )
                : Text(
                    text,
                    style: AppTextStyle.button.copyWith(color: AppColor.white),
                  ),
          ),
        ),
      ),
    );
  }

  // ------------------ Google Button ------------------ //
  static Widget googleButton({required VoidCallback onTap}) {
    return SizedBox(
      height: 50,
      child: Material(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColor.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Google logo
                Image.asset("assets/Google__G__logo.svg.webp", height: 22),
                const SizedBox(width: 12),
                Text(
                  "Sign in with Google",
                  style: AppTextStyle.subtitle.copyWith(
                    color: AppColor.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------ Center Divider ------------------ //
  static Widget dividerText(String text) {
    return Row(
      children: [
        Expanded(child: Divider(thickness: 1, color: AppColor.primaryLight)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            text,
            style: AppTextStyle.small.copyWith(color: AppColor.textLight),
          ),
        ),
        Expanded(child: Divider(thickness: 1, color: AppColor.primaryLight)),
      ],
    );
  }
}
