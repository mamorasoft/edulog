import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart'; // Pastikan path ini benar

class ClassController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // --- STATE REAKTIF ---
  var isLoading = false.obs;
  RxList<ClassesModel> classes = <ClassesModel>[].obs;

  RxnInt levelVal = RxnInt();

  List<int> getClassRangeFromSchoolName(String schoolName) {
    schoolName = schoolName.toUpperCase();

    if (schoolName.contains('SD')) {
      return List.generate(6, (i) => i + 1);
    } else if (schoolName.contains('SMP')) {
      return List.generate(3, (i) => i + 7);
    } else if (schoolName.contains('SMA') ||
        schoolName.contains('SMK') ||
        schoolName.contains('SMAK') ||
        schoolName.contains('SMKS')) {
      return List.generate(3, (i) => i + 10);
    }

    return [];
  }

  var selectedLevelFilter = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClasses();

    selectedLevelFilter.value =
        getClassRangeFromSchoolName(authC.schoolName.value!).first;
  }

  Future<void> fetchClasses() async {
    try {
      isLoading(true);

      classes.clear();

      final int? schoolId = authC.schoolId.value;
      if (schoolId == null) throw "Sesi berakhir, silakan login kembali.";

      final response = await supabase
          .from('classes')
          .select()
          .eq('school_id', schoolId)
          .order('level', ascending: true)
          .order('name', ascending: true);

      if (response == null) {}

      for (var element in response) {
        classes.add(ClassesModel(
            id: element['id'],
            idSchool: element['school_id'],
            name: element['name'],
            level: element['level'],
            major: element['major']));
      }
    } catch (e) {
      _showSnackbar("Gagal Memuat Data", e.toString(), isError: true);
    } finally {
      isLoading(false);
    }
  }

  Future<bool> saveClass(
      {int? id,
      required String name,
      required int level,
      String? major}) async {
    try {
      // Validasi Input Sederhana
      if (name.trim().isEmpty) {
        _showSnackbar("Peringatan", "Nama kelas tidak boleh kosong!",
            isError: true);
        return false;
      }

      isLoading(true);
      final int? schoolId = authC.schoolId.value;

      final Map<String, dynamic> payload = {
        'school_id': schoolId,
        'name': name.trim(),
        'level': level,
        'major': major?.trim() == "" ? null : major?.trim(),
        'is_active': true,
      };

      if (id != null) {
        // PROSES UPDATE
        await supabase.from('classes').update(payload).eq('id', id);
      } else {
        // PROSES CREATE
        await supabase.from('classes').insert(payload);
      }

      // Refresh data lokal agar UI terupdate
      await fetchClasses();

      _showSnackbar("Berhasil", "Data kelas berhasil disimpan.");
      return true;
    } on PostgrestException catch (e) {
      // Handle error jika nama kelas sudah ada (Unique Constraint di DB)
      if (e.code == '23505') {
        _showSnackbar(
            "Duplikat", "Nama kelas '$name' sudah terdaftar di sekolah ini.",
            isError: true);
      } else {
        _showSnackbar("Database Error", e.message, isError: true);
      }
      return false;
    } catch (e) {
      _showSnackbar("Error", e.toString(), isError: true);
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteClass(int id) async {
    try {
      isLoading(true);

      await supabase.from('classes').delete().eq('id', id);

      // Update list lokal secara instan tanpa fetch ulang ke server (biar cepat)
      classes.removeWhere((item) => item.id == id);

      _showSnackbar("Terhapus", "Data kelas telah dihapus dari sistem.");
    } on PostgrestException catch (e) {
      // Handle error jika kelas sudah ada relasi dengan tabel lain (misal: sudah ada jadwal)
      if (e.code == '23503') {
        _showSnackbar("Gagal Hapus",
            "Kelas ini tidak bisa dihapus karena sudah memiliki data siswa atau jadwal.",
            isError: true);
      } else {
        _showSnackbar("Database Error", e.message, isError: true);
      }
    } catch (e) {
      _showSnackbar("Error", e.toString(), isError: true);
    } finally {
      isLoading(false);
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red.shade800 : const Color(0xFF1565C0),
      colorText: Colors.white,
      margin: const EdgeInsets.all(15),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
          color: Colors.white),
    );
  }
}
