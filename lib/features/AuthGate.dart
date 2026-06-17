import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/features/SplashScreen.dart';
import 'package:dahsboard_admin_edulog/features/dashboard/screens/LoginScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthGate extends StatelessWidget {
  final authC = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (authC.isChecking.value) {
        return const SplashScrreen();
      }

      return LoginScreen();
    });
  }
}
