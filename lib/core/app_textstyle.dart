import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_color.dart';

class AppTextStyle {
  static TextStyle title = GoogleFonts.poppins(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColor.textDark,
  );

  static TextStyle subtitle = GoogleFonts.poppins(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColor.textLight,
  );

  static TextStyle button = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColor.white,
  );

  static TextStyle text = GoogleFonts.poppins(
    fontSize: 14,
    color: AppColor.textDark,
  );

  static TextStyle small = GoogleFonts.poppins(
    fontSize: 12,
    color: AppColor.textLight,
  );
}
