import 'dart:developer';

import 'package:dahsboard_admin_edulog/GlobalsFunctions.dart';
import 'package:dahsboard_admin_edulog/features/dashboard/screens/LoginScreen.dart';
import 'package:dahsboard_admin_edulog/features/layout/AdminLayout.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  final supabase = Supabase.instance.client;

  final schoolId = Rxn<int>();
  final schoolName = Rxn<String>();
  final schoolCode = Rxn<String>();
  final schoolLogo = Rxn<String>();
  final schoolAddress = Rxn<String>();

  var isChecking = true.obs;

  final isLoggedIn = false.obs;
  final isLoading = true.obs;
  final profile = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();

    checkSession();
  }

  Future<void> checkSession() async {
    isChecking.value = true;

    supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;

      // print("session " + session.toString());

      if (session == null) {
        isLoggedIn.value = false;

        goLogin();
      } else {
        isLoggedIn.value = true;
        _loadProfile(session.user.id);
      }
    });

    isChecking.value = false;
  }

  void setSession(Map<String, dynamic> res) {
    schoolId.value = res['schools']['id'];
    schoolName.value = res['schools']['name'];
    schoolCode.value = res['schools']['code'];
    schoolLogo.value = GlobalsFunctions.getImageUrl(res['schools']['logo_url']);
    schoolAddress.value = res['schools']['location'];
  }

  Future<void> _loadProfile(String userId) async {
    try {
      isLoading.value = true;

      final res = await supabase
          .from('school_users')
          .select('role,schools(*)')
          // .eq('user_id', userId)
          .single();

      log("coki " + res.toString());
      //insert ke auth globals
      setSession(res);

      if (res == null) {
        await logout();
        return;
      }
      
      profile.value = res;
      Get.offAll(() => const AdminLayout());
    } catch (e) {
      await logout();
    } finally {
      isLoading.value = false;
    }
  }

  void goLogin() {
    Get.offAll(() => LoginScreen());
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    goLogin();
  }
}
