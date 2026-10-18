import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/constants/App_colors.dart';
import 'package:taskify/auth/sign_up_screen.dart';
import 'package:taskify/auth/widgets/bordered_text_field.dart';
import 'package:taskify/auth/widgets/field_label.dart';
import 'package:taskify/controllers/auth_controller.dart';
import 'package:taskify/responsiveness.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSwitchToSignUp;

  const LoginScreen({super.key, required this.onSwitchToSignUp});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthController authController;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  static const Color fieldFill = Color(0xFFF7F5F0);
  static const Color primaryIndigo = Color(0xFF5B4FE9);
  static const Color borderBlack = Colors.black;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  BoxDecoration _hardBorderDecoration({
    required Color color,
    double radius = 16,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderBlack, width: 2.2),
      boxShadow: const [
        BoxShadow(color: Colors.black, offset: Offset(3, 3), blurRadius: 0),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bubblegum,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.07),
              Center(
                child: Text(
                  'WELCOME BACK!',
                  style: GoogleFonts.poppins(
                    fontSize: 35,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              FieldLabel(text: 'EMAIL ADDRESS'),
              const SizedBox(height: 8),
              BorderedTextField(
                controller: _emailController,
                hintText: 'Enter Your Email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                decoration: _hardBorderDecoration(color: fieldFill),
              ),
              const SizedBox(height: 18),

              FieldLabel(text: 'PASSWORD'),
              const SizedBox(height: 8),
              BorderedTextField(
                controller: _passwordController,
                hintText: '••••••••',
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                decoration: _hardBorderDecoration(color: fieldFill),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: Colors.black45,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 26),

              // LOGIN button
              Obx(
                () => GestureDetector(
                  // Disable tapping again while a login is already in flight
                  onTap: authController.isLoading.value
                      ? null
                      : () => authController.login(
                          email: _emailController.text,
                          password: _passwordController.text,
                          context: context,
                        ),
                  child: Container(
                    height: 54,
                    decoration: _hardBorderDecoration(
                      color: primaryIndigo,
                      radius: 16,
                    ),
                    child: Center(
                      child: authController.isLoading.value
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              'Login',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.04),

              Center(
                child: GestureDetector(
                  onTap:widget.onSwitchToSignUp,
                  // Get.to()/Get.off() NAHI
                  child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Don't have an account?  ",
                        style: GoogleFonts.nunito(
                          fontSize: 17,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: 'Sign Up',
                        style: GoogleFonts.nunito(
                          fontSize: 17,
                          color: primaryIndigo,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              )],
          ),
        ),
      ),
    );
  }
}
