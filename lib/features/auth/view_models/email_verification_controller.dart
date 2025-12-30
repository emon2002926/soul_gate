import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:soul_gate/core/widgets/snackbar/custome_snackbar.dart';
import 'dart:convert';

import '../../../core/routes/app_routes.dart';

class EmailVerificationController extends GetxController {
  final TextEditingController emailController = TextEditingController();

  // Timer for resend countdown
  Timer? resendTimer;
  final resendCountdown = 0.obs;
  final isLoading = false.obs;
  final hasCodeBeenSent = false.obs;

  // Updated Base URL
  static final String baseUrl = 'https://sofiapi.dsrt321.online/api';

  void startResendCountdown(int seconds) {
    resendCountdown.value = seconds;
    resendTimer?.cancel();
    resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> sendVerificationCode() async {
    if (emailController.text.trim().isEmpty) {
      // Get.snackbar(
      //   "Error",
      //   "Please enter your email address",
      //   snackPosition: SnackPosition.TOP,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      CustomeSnackbar.error("Please enter your email address");
      return;
    }

    if (!GetUtils.isEmail(emailController.text.trim())) {
      // Get.snackbar(
      //   "Error",
      //   "Please enter a valid email address",
      //   snackPosition: SnackPosition.TOP,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      CustomeSnackbar.error("Please enter a valid email address");
      return;
    }

    try {
      isLoading.value = true;

      final url = Uri.parse('$baseUrl/auth/forgot-password/');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': emailController.text.trim()}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        hasCodeBeenSent.value = true;
        startResendCountdown(60); // 1 minute countdown

        // Show success message
        String message = responseData['message'] ?? 'OTP sent to your email';

        // Get.snackbar(
        //   "Success",
        //   message,
        //   snackPosition: SnackPosition.TOP,
        //   backgroundColor: const Color(0xFF4CAF50),
        //   colorText: Colors.white,
        // );
        CustomeSnackbar.success(message);

        // Navigate to OTP verification
        continueToOtpVerification();
      } else {
        // Handle error response
        // Get.snackbar(
        //   "Error",
        //   responseData['message'] ?? 'Failed to send verification code',
        //   snackPosition: SnackPosition.TOP,
        //   backgroundColor: Colors.red,
        //   colorText: Colors.white,
        // );
        CustomeSnackbar.error(
          responseData['message'] ?? 'Failed to send verification code',
        );
      }
    } catch (e) {
      // Get.snackbar(
      //   "Error",
      //   "Something went wrong: ${e.toString()}",
      //   snackPosition: SnackPosition.TOP,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      CustomeSnackbar.error("Something went wrong: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendCode() async {
    if (resendCountdown.value > 0) {
      // Get.snackbar(
      //   "Please Wait",
      //   "You can resend code in ${resendCountdown.value} seconds",
      //   snackPosition: SnackPosition.TOP,
      //   backgroundColor: Colors.orange,
      //   colorText: Colors.white,
      // );
      CustomeSnackbar.warning(
        "You can resend code in ${resendCountdown.value} seconds",
      );
      return;
    }

    try {
      isLoading.value = true;

      final url = Uri.parse('$baseUrl/auth/forgot-password/');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': emailController.text.trim()}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        startResendCountdown(60); // 1 minute countdown for next resend

        // Show success message
        String message = responseData['message'] ?? 'OTP sent to your email';

        // Get.snackbar(
        //   "Code Sent",
        //   message,
        //   snackPosition: SnackPosition.TOP,
        //   backgroundColor: Colors.blueAccent,
        //   colorText: Colors.white,
        // );
        CustomeSnackbar.success(message);

        // Optionally navigate to OTP verification again
        continueToOtpVerification();
      } else {
        // Get.snackbar(
        //   "Error",
        //   responseData['message'] ?? 'Failed to resend code',
        //   snackPosition: SnackPosition.TOP,
        //   backgroundColor: Colors.red,
        //   colorText: Colors.white,
        // );
        CustomeSnackbar.error(
          responseData['message'] ?? 'Failed to resend code',
        );
      }
    } catch (e) {
      // Get.snackbar(
      //   "Error",
      //   "Something went wrong: ${e.toString()}",
      //   snackPosition: SnackPosition.TOP,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      CustomeSnackbar.error("Something went wrong: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> continueToOtpVerification() async {
    // Navigate to OTP verification with context
    Get.toNamed(
      AppRoutes.otpVerifyPage,
      arguments: {"isFromSignUp": false, "email": emailController.text.trim()},
    );
  }

  @override
  void onClose() {
    resendTimer?.cancel();
    emailController.dispose();
    super.onClose();
  }
}
