import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/constants/App_colors.dart';
import 'package:taskify/auth/widgets/bordered_text_field.dart';
import 'package:taskify/auth/widgets/field_label.dart';
import 'package:taskify/responsiveness.dart';
import 'package:taskify/screens/task_home_screen.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import 'auth_gate.dart';
import 'login_screen.dart';
import 'package:taskify/auth/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSwitchToLogin;

  const SignUpScreen({super.key, required this.onSwitchToLogin});

  // const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  FirebaseAuth auth = FirebaseAuth.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  //  off-white fields, indigo primary button,
  // solid black borders + hard offset shadows throughout.
  static const Color fieldFill = Color(0xFFF7F5F0);
  static const Color primaryIndigo = Color(0xFF5B4FE9);
  static const Color borderBlack = Colors.black;

  late final AuthController authController;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    _nameController.dispose();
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
              SizedBox(height: MediaQueryu.getScreenHeight(context) * 0.03),
              // Heading
              Center(
                child: Text(
                  'CREATE ACCOUNT',
                  style: GoogleFonts.poppins(
                    fontSize: 35,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Sign up to start syncing your Bento tasks',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // FULL NAME
              FieldLabel(text: 'NAME'),
              SizedBox(height: 8),
              BorderedTextField(
                controller: _nameController,
                hintText: 'Your Name',
                icon: Icons.person_outline,
                decoration: _hardBorderDecoration(color: fieldFill),
              ),
              const SizedBox(height: 18),

              // EMAIL ADDRESS
              FieldLabel(text: 'EMAIL ADDRESS'),
              const SizedBox(height: 8),
              BorderedTextField(
                controller: _emailController,
                hintText: 'Your Email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                decoration: _hardBorderDecoration(color: fieldFill),
              ),
              const SizedBox(height: 18),

              // PASSWORD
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

              // SIGN UP button
              Obx(
                () => GestureDetector(
                  onTap: authController.isLoading.value
                      ? null // prevents double-tap firing multiple signups while one is in flight
                      : () => authController.signUp(
                    name: _nameController.text,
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
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'SIGN UP',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Divider "OR CONTINUE WITH"
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: Colors.black26, thickness: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'OR CONTINUE WITH',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.black45,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: Colors.black26, thickness: 1),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Google sign-up button — only option, as requested
              GestureDetector(
                onTap: () {
                  // TODO: wire this up to your Google Sign-In flow
                },
                child: Container(
                  height: 52,
                  decoration: _hardBorderDecoration(
                    color: Colors.white,
                    radius: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Swap this for a proper Google "G" logo asset/icon
                      // package (e.g. `flutter_svg` with the official G logo)
                      // for pixel-perfect branding.
                      const Icon(
                        Icons.g_mobiledata,
                        size: 26,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Sign up with Google',
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),

              // Bottom link
              Center(
                child: GestureDetector(
                  onTap: widget.onSwitchToLogin,
                  // Navigator.push()/Get.off() NAHI                  },
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Already have an account?  ",
                          style: GoogleFonts.nunito(
                            fontSize: 17,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        TextSpan(
                          text: 'Log In',
                          style: GoogleFonts.nunito(
                            fontSize: 17,
                            color: primaryIndigo,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                          ),
                          // For an actual tappable link, wrap this in a
                          // GestureDetector/RichText with a TapGestureRecognizer,
                          // or just swap this whole widget for a Row + TextButton.
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
