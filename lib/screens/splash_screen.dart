import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth/auth_gate.dart';
import '../responsiveness.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Get.offAll(() => const AuthGate());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            Image.asset(
              'assets/images/app_icon.png',
              fit: BoxFit.scaleDown,
              height: MediaQueryu.getScreenHeight(context) * 0.165,
              width: MediaQueryu.getScreenWidth(context) * 0.3,

            ),
            Text('Taskify ',
             style: GoogleFonts.fredoka(
              fontSize: 50,
              //  color: AppColors.white
            ),
            )
          ],
        ),
      ),
    );
  }
}