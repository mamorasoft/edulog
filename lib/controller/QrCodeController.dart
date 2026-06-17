import 'dart:math';

import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QrCodeController extends GetxController {
  final supabase = Supabase.instance.client;

  final authC = Get.find<AuthController>();

  var isloading = false.obs;

  Rx<TextEditingController> schoolName = TextEditingController().obs;

  RxnString name = RxnString();
  RxnString code = RxnString();
  RxnString key = RxnString();
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();

    schoolName.value.text = authC.schoolName.value!;
    code.value = authC.schoolCode.value!;
  }

  addNewKey() async {
    try {
      isloading(true);
        await supabase
          .from('schools')
          .update({"code": key.value})
          // .eq('id', authC.schoolId.value)
          .eq('name', authC.schoolName.value)
          .select();
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isloading(false);
    }
  }

  regenerateKey() {
    print("asasasa");
    // setState(() {
    key.value =
        "SCH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}-${Random().nextInt(99)}";
    // });

    code.value = key.value;
    print("asd" + key.value.toString());
  }

  autoGenerateSchoolName() {
    final prefixes = ['SMK', 'SMA', 'SMP', 'SD', 'Academy', 'Global', 'Insan'];
    final names = [
      'Unggul',
      'Madani',
      'Prestasi',
      'Digital',
      'Cendekia',
      'Harapan',
      'Creative'
    ];
    final cities = ['Surabaya', 'Jakarta', 'Bandung', 'Malang', 'Yogyakarta'];

    final random = Random();
    String newName =
        "${prefixes[random.nextInt(prefixes.length)]} ${names[random.nextInt(names.length)]} ${cities[random.nextInt(cities.length)]}";

    schoolName.value.text = newName;
    name.value = newName;
  }

  copyKey() {
    Clipboard.setData(ClipboardData(text: key.value ?? code.value!));
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      const SnackBar(
        content: const Text("Token berhasil disalin ke clipboard!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  showGenerateConfirmation() {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: AppColors.orange50,
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.warning_amber_rounded,
                    color: AppColors.orange500),
              ),
              const SizedBox(width: 12),
              const Text("Reset Identitas?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            "Tindakan ini akan mengubah Token & QR Code sekolah. Siswa lama harus scan ulang untuk bisa login kembali.",
            style: TextStyle(color: AppColors.slate600, height: 1.5),
          ),
          actionsPadding: const EdgeInsets.all(20),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal",
                  style: TextStyle(color: AppColors.slate500)),
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.red600,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () async {
                  regenerateKey();
                  await addNewKey();
                  authC.schoolCode.value = code.value;
                  Get.back();
                  // _generateFullConfig();
                },
                child: Obx(() {
                  if (isloading.value) {
                    return const SizedBox(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    );
                  }
                  return Text("Ya, Reset Sekarang",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold));
                })),
          ],
        );
      },
    );
  }
}
