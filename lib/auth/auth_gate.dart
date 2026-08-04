import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskify/auth/sign_up_screen.dart';
import 'package:taskify/screens/task_home_screen.dart';
import '../controllers/auth_controller.dart';
import '../controllers/task_controller.dart';
import '../screens/splash_screen.dart';
import 'login_screen.dart';
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find();

    return Obx(() {
      final user = authController.firebaseUser.value;

      // if (authController.isLoading.value) {
      //   return const SplashScreen();
      // }

      if (user == null) {
        if (Get.isRegistered<TaskController>()) {
          Get.delete<TaskController>();
        }
        return const AuthScreenSwitcher();
      }

      if (!Get.isRegistered<TaskController>()) {
        Get.put(TaskController());
      }

      return const TaskHomeScreen();
    });
  }
}
class AuthScreenSwitcher extends StatefulWidget {
  const AuthScreenSwitcher({super.key});

  @override
  State<AuthScreenSwitcher> createState() => _AuthScreenSwitcherState();
}

class _AuthScreenSwitcherState extends State<AuthScreenSwitcher> {
  bool _showLogin = false; // false = SignUp, true = Login

  void toggleScreen() {
    setState(() => _showLogin = !_showLogin);
  }

  @override
  Widget build(BuildContext context) {
    return _showLogin
        ? LoginScreen(onSwitchToSignUp: toggleScreen)
        : SignUpScreen(onSwitchToLogin: toggleScreen);
  }
}