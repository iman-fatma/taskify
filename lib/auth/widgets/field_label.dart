import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// Small bold uppercase label above each field ("EMAIL ADDRESS", etc.)
class FieldLabel extends StatelessWidget {
  final String text;

  const FieldLabel({super.key, required this.text, });

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: GoogleFonts.nunito(
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        color: Colors.black,
        letterSpacing: 0.3,
      ),
    );
  }
}