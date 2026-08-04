import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../responsiveness.dart';

/// One reusable bordered input field with a leading icon — used for
/// name, email, and password so the style only needs to be defined once.

class BorderedTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final BoxDecoration decoration;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const BorderedTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    required this.decoration,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: decoration,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: GoogleFonts.nunito(fontSize: 18, color: Colors.black87),
        decoration: InputDecoration(
          border: InputBorder.none,
          isCollapsed: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Icon(icon, size: 20, color: Colors.black45),
          suffixIcon: suffixIcon,
          hintText: hintText,
          hintStyle: GoogleFonts.nunito(fontSize: 14.5, color: Colors.black38),
        ),
      ),
    );
  }
}
