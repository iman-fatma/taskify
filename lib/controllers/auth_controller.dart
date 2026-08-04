import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:taskify/auth/auth_snackbar.dart';
import 'package:taskify/auth/login_screen.dart';
import 'package:taskify/controllers/task_controller.dart';
import 'package:taskify/screens/task_home_screen.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final RxBool isLoading = false.obs;
  final Rx<User?> firebaseUser = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();

    firebaseUser.bindStream(FirebaseAuth.instance.authStateChanges());

    ever(firebaseUser, (_) {
      isLoading.value = false;
    });
  }

  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      showAppSnackbar(context, title: 'Something is missing', message: 'please enter both email and password');
      return;
    }

    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      showAppSnackbar(context, title: 'Login Failed', message: e.message ?? 'Something went wrong. Please try again.', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      // Get.snackbar('Missing info', 'Please enter both email and password');
      showAppSnackbar(context, title: 'Missing info', message: 'Please enter both email and Password',isError: true,);

      return;
    }

    try {
      isLoading.value = true;

      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

     // Get.snackbar('Success', 'Registration successful');
      showAppSnackbar(context, title: 'Success', message: 'Registeration Successful',isError: false);



    } on FirebaseAuthException catch (e) {
      // Get.snackbar(
      //   'Sign up failed',
      //   e.message ?? 'Something went wrong. Please try again.',
      // );
      showAppSnackbar(context, title: 'SignUp Failed', message: e.message as String , isError: true);

    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Out Failed', e.message ?? 'Something went wrong. Please try again.');
    } catch (e) {
      Get.snackbar('Sign Out Failed', 'An unexpected error occurred. Please try again.');
    }
  }
}