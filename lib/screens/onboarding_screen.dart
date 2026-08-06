import 'package:flutter/material.dart';
import 'package:foodify/consts/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:foodify/responsiveness.dart';
import 'package:foodify/widgets/custom_gradient_button.dart';
import 'package:foodify/widgets/custom_top_bar.dart';
import 'package:foodify/models/onboarding_model.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // PageController drives BOTH the PageView and the SmoothPageIndicator —
  // that's the whole trick to keeping dots in sync with swipes, you don't
  // manage index for the indicator manually.
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToCreateAccount() {
    // Navigator.pushReplacementNamed(context, '/create-account');
  }

  void _goToLogin() {
    // Navigator.pushNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == onboardingData.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomTopBar(
        // Skip only shows if it's not the last page — small UX polish,
        // no point showing "Skip" when there's nothing left to skip.
      text: 'Skip',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingData.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final item = onboardingData[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style:  GoogleFonts.dmSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.06),
                        // Expanded here so the image fills remaining space
                        // and scales cleanly across phone sizes — no fixed
                        // height that breaks on smaller screens.
                        SizedBox(
                          height: MediaQueryu.getScreenHeight(context) * 0.4,
                          width: double.infinity,
                          child: Image.asset(item.image, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController,
              count: onboardingData.length,
              effect: const WormEffect(
                dotHeight: 8,
                dotWidth: 8,
                spacing: 6,
                activeDotColor: Color(0xFFFF7A00),
                dotColor: Color(0xFFE0E0E0),
              ),
            ),
      SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.07,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CustomGradientButton(
                text: 'Create an account',
                onPressed: _goToCreateAccount,
              ),
            ),
            SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.01,
            ),
            TextButton(
              onPressed: _goToLogin,
              child: Text(
                'login',
                style:  GoogleFonts.montserrat(
                  color: AppColors.logoColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}