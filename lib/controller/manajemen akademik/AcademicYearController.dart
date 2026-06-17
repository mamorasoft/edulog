import 'dart:ui';

import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/AcademicModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart'; // Sesuaikan path-nya

class AcademicYearController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // --- OBSERVABLES ---
  var isLoading = false.obs;
  var academicYears = <Map<String, dynamic>>[].obs;

  RxList<AcademicModel> listData = <AcademicModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAcademicYears(); // Otomatis load data saat halaman dibuka
  }

  // =======================================================
  // 1. READ (Ambil Data Tahun Ajaran)
  // =======================================================
  Future<void> fetchAcademicYears() async {
    try {
      isLoading(true);
      final int? schoolId = authC.schoolId.value;
      if (schoolId == null)
        throw Exception("Sesi tidak valid. School ID kosong.");

      listData.clear();

      // Ambil data dari Supabase, urutkan dari ID terbesar (terbaru) ke bawah
      final response = await supabase
          .from('academic_years')
          .select()
          .eq('school_id', schoolId)
          .order('id', ascending: false);

      // academicYears.assignAll(List<Map<String, dynamic>>.from(response));

      if (response == null) {}

      for (var element in response) {
        listData.add(AcademicModel(
            id: element['id'],
            schoolId: element['school_id'],
            nama: element['name'],
            semester: element['semester'],
            isActive: element['is_active']));
      }
    } catch (e) {
      Get.snackbar(
          "Error Fetch Data", "Gagal memuat tahun ajaran: ${e.toString()}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
      rethrow;
    } finally {
      isLoading(false);
    }
  }

  // =======================================================
  // 2. CREATE (Tambah Tahun Ajaran Baru)
  // =======================================================
  Future<bool> addAcademicYear(
      String name, String semester, bool isActive) async {
    try {
      final int? schoolId = authC.schoolId.value;

      // Insert data baru dan minta kembalian id-nya (.select().single())
      final response = await supabase
          .from('academic_years')
          .insert({
            'school_id': schoolId,
            'name': name,
            'semester': semester,
            'is_active': isActive,
          })
          .select()
          .single();

      // LOGIKA PINTAR: Jika yang baru ini diset AKTIF, matikan yang lama
      if (isActive) {
        await _deactivateOtherYears(response['id'], schoolId!);
      }

      await fetchAcademicYears(); // Refresh list di UI
      Get.snackbar(
          "Sukses", "Tahun Ajaran $name ($semester) berhasil ditambahkan!",
          backgroundColor: const Color(0xFFDCFCE7),
          colorText: const Color(0xFF15803D));
      return true;
    } catch (e) {
      Get.snackbar("Gagal Tambah", "Terjadi kesalahan: ${e.toString()}",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
      return false;
    }
  }

  // =======================================================
  // 3. UPDATE (Edit Tahun Ajaran)
  // =======================================================
  Future<bool> updateAcademicYear(
      int id, String name, String semester, bool isActive) async {
    try {
      final int? schoolId = authC.schoolId.value;

      // Update data berdasarkan ID

      print("asad " + id.toString() + "/ " + name);
      await supabase
          .from('academic_years')
          .update({
            'name': name,
            'semester': semester,
            'is_active': isActive,
          })
          .eq('id', id)
          .eq('school_id', schoolId);

      if (isActive) {
        await _deactivateOtherYears(id, schoolId!);
      }

      await fetchAcademicYears(); // Refresh list
      Get.snackbar("Berhasil", "Data Tahun Ajaran berhasil diperbarui.",
          backgroundColor: const Color(0xFFDCFCE7),
          colorText: const Color(0xFF15803D));
      return true;
    } catch (e) {
      Get.snackbar("Gagal Edit", "Terjadi kesalahan: ${e.toString()}",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
      return false;
    }
  }

  // =======================================================
  // 4. DELETE (Hapus Tahun Ajaran)
  // =======================================================
  Future<bool> deleteAcademicYear(int id) async {
    try {
      // Hapus data di Supabase (Catatan: karena di tabel kita set ON DELETE CASCADE,
      // jadwal yang pakai ID ini bakal ikut terhapus otomatis. Ini aman biar database gak kotor)
      await supabase.from('academic_years').delete().eq('id', id);

      // Hapus dari state tanpa perlu nunggu fetch ulang biar UI terasa ngebut
      academicYears.removeWhere((item) => item['id'] == id);

      Get.snackbar("Dihapus", "Tahun Ajaran berhasil dihapus.",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
      return true;
    } catch (e) {
      // Biasanya error jika ada constraint lain yang menghalangi
      Get.snackbar("Gagal Hapus",
          "Data ini mungkin sedang digunakan di Jadwal. \nDetail: ${e.toString()}",
          backgroundColor: const Color(0xFFFEF08A),
          colorText: const Color(0xFF854D0E));
      return false;
    }
  }

  // =======================================================
  // HELPER: Fungsi Mematikan Tahun Ajaran Lain
  // =======================================================
  Future<void> _deactivateOtherYears(int activeId, int schoolId) async {
    // Cari semua data di school ini, KECUALI id yang baru/diedit, lalu set is_active = false
    await supabase
        .from('academic_years')
        .update({'is_active': false})
        .eq('school_id', schoolId)
        .neq('id', activeId); // .neq = Not Equal (Tidak sama dengan)
  }

  showFormModal(BuildContext context, {AcademicModel? existingData}) {
    bool isEdit = existingData != null;

    // State Form
    TextEditingController nameCtrl =
        TextEditingController(text: existingData?.nama ?? "2025/2026");
    String semesterVal = existingData?.semester ?? "Ganjil";
    bool isActiveVal = existingData?.isActive ?? false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titlePadding: const EdgeInsets.all(24),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: isEdit
                        ? Colors.orange.withOpacity(0.1)
                        : Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(
                    isEdit ? Icons.edit_rounded : Icons.add_to_photos_rounded,
                    color: isEdit ? Colors.orange : const Color(0xFF1565C0)),
              ),
              const SizedBox(width: 16),
              Text(isEdit ? "Edit Periode Akademik" : "Tambah Periode Baru",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.slate800)),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Input Name
                buildFormLabel("Tahun Ajaran (Contoh: 2025/2026)"),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: "Masukkan tahun ajaran",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: AppColors.slate300)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: AppColors.slate300)),
                    focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        borderSide: BorderSide(color: Color(0xFF1565C0))),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Input Semester
                buildFormLabel("Semester"),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate300),
                      borderRadius: BorderRadius.circular(10)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: semesterVal,
                      items: ['Ganjil', 'Genap']
                          .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (val) =>
                          setModalState(() => semesterVal = val!),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Toggle Is Active
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color:
                          isActiveVal ? Colors.blue.shade50 : AppColors.slate50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isActiveVal
                              ? Colors.blue.shade200
                              : AppColors.slate200)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Set Sebagai Aktif",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isActiveVal
                                        ? const Color(0xFF1565C0)
                                        : AppColors.slate700)),
                            const SizedBox(height: 4),
                            const Text(
                                "Jadwal dan absensi akan menggunakan periode ini.",
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.slate500,
                                    height: 1.2)),
                          ],
                        ),
                      ),
                      Switch(
                        value: isActiveVal,
                        activeColor: const Color(0xFF1565C0),
                        onChanged: (val) =>
                            setModalState(() => isActiveVal = val),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.all(24),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal",
                  style: TextStyle(
                      color: AppColors.slate500, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (isEdit) {
                  print("cuk cuk " + existingData.nama.toString());
                  updateAcademicYear(existingData.id!, nameCtrl.text,
                      semesterVal, isActiveVal);
                } else {
                  addAcademicYear(nameCtrl.text, semesterVal, isActiveVal);
                }

                if (isActiveVal) {
                  for (var item in listData) {
                    if (item.nama != nameCtrl.text ||
                        item.semester != semesterVal) {
                      item.isActive = false;
                    }
                  }
                }
                Navigator.pop(context);
              },
              icon:
                  const Icon(Icons.save_rounded, color: Colors.white, size: 18),
              label: const Text("Simpan",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          ],
        );
      }),
    );
  }

  Widget buildFormLabel(String label) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.slate700)));
  }
}
