import 'dart:developer';

import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginController extends GetxController {
  final supabase = Supabase.instance.client;

  // Hapus .obs pada TextEditingController karena tidak perlu observable stream
  // Cukup variabel isObscure, isLoading, dll yang reaktif.
  final npsnController = TextEditingController();
  final passwordController = TextEditingController();
  
  var isObscure = true.obs;
  var rememberMe = true.obs;

  final isLoading = false.obs;

  // --- FUNGSI LOGIN ---
  Future<void> login() async {
    // 1. Validasi Input Kosong
    if (npsnController.text.trim().isEmpty) {
      Get.snackbar("Peringatan", "NPSN/Email tidak boleh kosong",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      Get.snackbar("Peringatan", "Password tidak boleh kosong",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      
      // Gunakan trim() untuk menghapus spasi tidak sengaja di awal/akhir
      final email = npsnController.text.trim();
      
      log("Login attempt: $email");

      // 2. Eksekusi Login Supabase
      await supabase.auth.signInWithPassword(
        email: email,
        password: passwordController.text,
      );

      log("Login Success");

      // JANGAN NAVIGASI DI SINI (Logic Bisnis Tetap)
      // Memanggil AuthController agar listener state change bekerja
      try {
        Get.find<AuthController>();
      } catch (e) {
        log("AuthController not found: $e");
      }

    } on AuthException catch (e) {
      // Handling Error spesifik dari Supabase (Password salah, User not found, dll)
      Get.snackbar("Login Gagal", e.message,
          backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      log("Auth Error: ${e.message}");
    } catch (e) {
      // Handling Error umum
      Get.snackbar("Error", "Terjadi kesalahan sistem: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
      log("General Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- FUNGSI LUPA PASSWORD ---
  Future<void> resetPassword() async {
    // Validasi email harus diisi dulu agar Supabase tahu mau kirim ke mana
    if (npsnController.text.trim().isEmpty) {
      Get.snackbar("Info", "Masukkan Email/NPSN Anda terlebih dahulu di kolom atas.",
          backgroundColor: Colors.blue, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      final email = npsnController.text.trim();

      // Fitur Reset Password Supabase
      await supabase.auth.resetPasswordForEmail(
        email,
        // redirectTo: 'io.supabase.flutter://reset-callback/', // Opsional: jika pakai deep link
      );

      Get.snackbar("Sukses", "Link reset password telah dikirim ke email $email. Silakan cek Inbox/Spam.",
          backgroundColor: Colors.green, colorText: Colors.white, duration: const Duration(seconds: 4));
      
    } on AuthException catch (e) {
      Get.snackbar("Gagal Reset", e.message,
          backgroundColor: Colors.red, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Gagal mengirim permintaan reset.",
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
  
  @override
  void onClose() {
    npsnController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}