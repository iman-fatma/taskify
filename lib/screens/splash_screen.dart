import 'dart:async';
import 'package:foodify/screens/onboarding_screen.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Timer(Duration(seconds: 3), (){if(mounted){
      Get.to(OnboardingScreen());
    }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
      child:Image.asset('assets/images/logo.png'),
      ),
    );
  }
}
