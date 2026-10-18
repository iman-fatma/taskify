import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskify/auth/auth_snackbar.dart';
import 'package:taskify/models/user_model.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxBool isLoading = false.obs;
  final Rx<User?> firebaseUser = Rx<User?>(null);

  // Holds the user's Firestore profile (name, email, etc.)
  final Rx<UserModel?> userModel = Rx<UserModel?>(null);

  // Live connection to the user's Firestore document.
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  @override
  void onInit() {
    super.onInit();

    firebaseUser.bindStream(
      FirebaseAuth.instance.authStateChanges(),
    );

    ever(firebaseUser, (User? user) {
      isLoading.value = false;

      if (user != null) {
        _listenToUserProfile(user.uid);
      } else {
        _profileSub?.cancel();
        _profileSub = null;
        userModel.value = null;
      }
    });
  }

  @override
  void onClose() {
    _profileSub?.cancel();
    super.onClose();
  }

  // =========================
  // SAFE SNACKBAR HELPER
  // =========================

  /// Shows a snackbar and can never crash the caller.
  /// - Screen still alive  -> use your custom showAppSnackbar.
  /// - Screen already gone -> fall back to Get.snackbar, which does not
  ///   need a BuildContext at all.
  void _showSnack(
      BuildContext context, {
        required String title,
        required String message,
        required bool isError,
      }) {
    try {
      if (context.mounted) {
        showAppSnackbar(
          context,
          title: title,
          message: message,
          isError: isError,
        );
      } else {
        Get.snackbar(
          title,
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: isError ? Colors.red : Colors.green,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      // A snackbar failing must never break login or sign up.
      debugPrint('Snackbar failed: $e');
    }
  }

  // =========================
  // FIRESTORE: SAVE USER
  // =========================

  Future<void> _saveUserToFirestore({
    required String uid,
    required String name,
    required String email,
  }) async {
    final UserModel newUser = UserModel(
      uid: uid,
      name: name,
      email: email,
    );

    await _firestore
        .collection('users')
        .doc(uid)
        .set(newUser.toMap(), SetOptions(merge: true));
  }

  // =========================
  // FIRESTORE: LIVE PROFILE LISTENER
  // =========================

  void _listenToUserProfile(String uid) {
    // Cancel any previous listener first.
    _profileSub?.cancel();

    _profileSub = _firestore.collection('users').doc(uid).snapshots().listen(
          (doc) {
        if (doc.exists && doc.data() != null) {
          userModel.value = UserModel.fromMap(doc.data()!);
        }
      },
      onError: (e) {
        debugPrint('Profile listener error: $e');
      },
    );
  }

  // =========================
  // LOGIN
  // =========================

  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    // Validate email
    if (email.trim().isEmpty) {
      _showSnack(
        context,
        title: 'Email Required',
        message: 'Please enter your email address.',
        isError: true,
      );
      return;
    }

    // Validate email format
    if (!_isValidEmail(email.trim())) {
      _showSnack(
        context,
        title: 'Invalid Email',
        message: 'Please enter a valid email address.',
        isError: true,
      );
      return;
    }

    // Validate password
    if (password.isEmpty) {
      _showSnack(
        context,
        title: 'Password Required',
        message: 'Please enter your password.',
        isError: true,
      );
      return;
    }

    try {
      isLoading.value = true;

      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Safety net: create a Firestore document for older accounts.
      final user = credential.user;
      if (user != null) {
        try {
          final doc = await _firestore.collection('users').doc(user.uid).get();
          if (!doc.exists) {
            await _saveUserToFirestore(
              uid: user.uid,
              name: user.displayName ?? '',
              email: user.email ?? email.trim(),
            );
          }
        } catch (e) {
          debugPrint('Profile check on login failed: $e');
        }
      }
    } on FirebaseAuthException catch (e) {
      _showSnack(
        context,
        title: 'Login Failed',
        message: _getFirebaseErrorMessage(e),
        isError: true,
      );
    } catch (e) {
      debugPrint('Login error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // SIGN UP
  // =========================

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    // Validate name
    if (name.trim().isEmpty) {
      _showSnack(
        context,
        title: 'Name Required',
        message: 'Please enter your name.',
        isError: true,
      );
      return;
    }

    // Validate name length
    if (name.trim().length < 2) {
      _showSnack(
        context,
        title: 'Invalid Name',
        message: 'Name must contain at least 2 characters.',
        isError: true,
      );
      return;
    }

    // Validate email
    if (email.trim().isEmpty) {
      _showSnack(
        context,
        title: 'Email Required',
        message: 'Please enter your email address.',
        isError: true,
      );
      return;
    }

    // Validate email format
    if (!_isValidEmail(email.trim())) {
      _showSnack(
        context,
        title: 'Invalid Email',
        message: 'Please enter a valid email address.',
        isError: true,
      );
      return;
    }

    // Password required
    if (password.isEmpty) {
      _showSnack(
        context,
        title: 'Password Required',
        message: 'Please enter your password.',
        isError: true,
      );
      return;
    }

    // At least 8 characters
    if (password.length < 8) {
      _showSnack(
        context,
        title: 'Weak Password',
        message: 'Password must contain at least 8 characters.',
        isError: true,
      );
      return;
    }

    // At least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      _showSnack(
        context,
        title: 'Weak Password',
        message: 'Password must contain at least one uppercase letter.',
        isError: true,
      );
      return;
    }

    // At least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      _showSnack(
        context,
        title: 'Weak Password',
        message: 'Password must contain at least one lowercase letter.',
        isError: true,
      );
      return;
    }

    // At least one number
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      _showSnack(
        context,
        title: 'Weak Password',
        message: 'Password must contain at least one number.',
        isError: true,
      );
      return;
    }

    // At least one special character
    if (!RegExp(r'[!@#$%^&*]').hasMatch(password)) {
      _showSnack(
        context,
        title: 'Weak Password',
        message:
        'Password must contain at least one special character (!@#\$%^&*).',
        isError: true,
      );
      return;
    }

    try {
      isLoading.value = true;

      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? user = userCredential.user;

      bool profileSaved = true;

      if (user != null) {
        // 1) Save the Firestore profile in its own try/catch so a
        //    failure here is visible and never hidden.
        try {
          await _saveUserToFirestore(
            uid: user.uid,
            name: name.trim(),
            email: email.trim(),
          );
          debugPrint('Firestore profile saved for ${user.uid}');
        } catch (e) {
          profileSaved = false;
          debugPrint('FIRESTORE SAVE FAILED: $e');
        }

        // 2) Save the name in Firebase Authentication.
        try {
          await user.updateDisplayName(name.trim());
          await user.reload();
        } catch (e) {
          debugPrint('Display name update failed: $e');
        }
      }

      // Show exactly ONE message at the end.
      if (profileSaved) {
        _showSnack(
          context,
          title: 'Success',
          message: 'Registration successful.',
          isError: false,
        );
      } else {
        _showSnack(
          context,
          title: 'Profile Not Saved',
          message: 'Your account was created, but saving your profile '
              'failed. Please check your connection.',
          isError: true,
        );
      }
    } on FirebaseAuthException catch (e) {
      _showSnack(
        context,
        title: 'Sign Up Failed',
        message: _getFirebaseErrorMessage(e),
        isError: true,
      );
    } catch (e) {
      debugPrint('Sign up error: $e');
      _showSnack(
        context,
        title: 'Sign Up Failed',
        message: 'Something went wrong. Please try again.',
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // =========================
  // SIGN OUT
  // =========================

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Sign Out Failed',
        _getFirebaseErrorMessage(e),
      );
    } catch (e) {
      Get.snackbar(
        'Sign Out Failed',
        'An unexpected error occurred. Please try again.',
      );
    }
  }

  // =========================
  // EMAIL VALIDATION
  // =========================

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(email);
  }

  // =========================
  // FIREBASE ERROR MESSAGES
  // =========================

  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
        return 'No account was found with this email.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';

      case 'email-already-in-use':
        return 'An account with this email already exists.';

      case 'weak-password':
        return 'The password is too weak. Please choose a stronger one.';

      case 'user-disabled':
        return 'This account has been disabled.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
}