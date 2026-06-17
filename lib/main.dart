import 'package:dahsboard_admin_edulog/Globals.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart';

import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/features/AuthGate.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
      url: Globals.URL_SUPABASE, anonKey: Globals.ANON_KEY);

  Get.put(AuthController(), permanent: true);

  runApp(GetMaterialApp(
    // initialBinding: InitialBinding(),
    debugShowCheckedModeBanner: false,
    title: 'EduLog Admin',
    theme: ThemeData(
      scaffoldBackgroundColor: AppColors.slate50,
      fontFamily: 'Roboto',
      useMaterial3: true,
      primaryColor: AppColors.blue600,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue600),
    ),
    home: AuthGate(),
  ));
}
