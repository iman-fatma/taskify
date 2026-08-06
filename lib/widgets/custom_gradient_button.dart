import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Reusable across the whole app (checkout, place-order, onboarding, etc).
/// Teacher's trick: never hardcode this button per-screen. One widget,
/// one place to change the brand look later.
///
/// Also note: I used `Material` + `InkWell` instead of `GestureDetector`.
/// GestureDetector works, but InkWell gives you the native ripple/splash
/// touch feedback for free — small detail, but it's what makes an app
/// *feel* like a real product instead of a prototype.
class CustomGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final bool isLoading;

  const CustomGradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 335,
    this.height = 55,
    this.isLoading = false,
  });

  static const _gradient = LinearGradient(
    colors: [Color(0xFFF9881F),
      Color(0xFFFF774C)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ,
      height: height,
      decoration: BoxDecoration(
        gradient: _gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xffCA42111A),
          )
        ]

      ),
      // Material + InkWell must wrap the gradient container like this
      // (Material transparent) so the ripple shows ON TOP of the gradient
      // instead of being hidden behind it.
      child: Material( shadowColor: Color(0xffCA42111A),
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.4,
              ),
            )
                : Text(
              text,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}