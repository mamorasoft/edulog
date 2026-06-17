import 'dart:ui';

import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart'; // Sesuaikan path-nya

class SubjectController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // --- OBSERVABLES ---
  var isLoading = false.obs;

  RxList<SubjectModel> listSubject = RxList();

  Rx<TextEditingController> search = TextEditingController().obs;

  final List<Color> avatarColors = [
    Colors.blue.shade100,
    Colors.green.shade100,
    Colors.orange.shade100,
    Colors.purple.shade100,
    Colors.red.shade100,
    Colors.teal.shade100,
    Colors.pink.shade100,
    Colors.indigo.shade100
  ];
  final List<Color> textColors = [
    Colors.blue.shade800,
    Colors.green.shade800,
    Colors.orange.shade800,
    Colors.purple.shade800,
    Colors.red.shade800,
    Colors.teal.shade800,
    Colors.pink.shade800,
    Colors.indigo.shade800
  ];

  // Data yang ditampilkan di UI (Bisa berubah saat di-search)
  RxList<SubjectModel> filteredSubjects = RxList();

  @override
  void onInit() {
    super.onInit();
    fetchSubjects();
  }

  // =======================================================
  // 1. READ (Ambil Data Matkul)
  // =======================================================
  Future<void> fetchSubjects() async {
    try {
      isLoading(true);

      listSubject.clear();
      final int? schoolId = authC.schoolId.value;
      if (schoolId == null)
        throw Exception("Sesi tidak valid. School ID kosong.");

      // Tarik data dan urutkan berdasarkan abjad A-Z biar rapi
      final response = await supabase
          .from('subjects')
          .select('id, name')
          .eq('school_id', schoolId)
          .order('name', ascending: true);

      if (response == null) {
        Get.snackbar("Perhatian", "Gagal memuat mata pelajaran",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFFEE2E2),
            colorText: const Color(0xFFB91C1C));
      }

      for (var element in response) {
        listSubject
            .add(SubjectModel(id: element['id'], subject: element['name']));
      }
      filteredSubjects.assignAll(listSubject);
    } catch (e) {
      Get.snackbar("Error Data", "Gagal memuat mata pelajaran: ${e.toString()}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
    } finally {
      isLoading(false);
    }
  }

  // Logika Pencarian Cepat (Real-time)
  void filterSearch(String query) {
    if (query.isEmpty) {
      filteredSubjects.assignAll(listSubject);
    } else {
      final result = listSubject
          .where((sub) => sub.subject
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();

      filteredSubjects.assignAll(result);
    }
  }

  showFormModal(BuildContext context, {SubjectModel? existingData}) {
    bool isEdit = existingData != null;
    TextEditingController nameCtrl =
        TextEditingController(text: existingData?.subject ?? "");
    String? errorText; // State untuk error validation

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
                    isEdit ? Icons.edit_note_rounded : Icons.post_add_rounded,
                    color: isEdit ? Colors.orange : const Color(0xFF1565C0)),
              ),
              const SizedBox(width: 16),
              Text(isEdit ? "Edit Mata Pelajaran" : "Tambah Mata Pelajaran",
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
                const Text("Nama Mata Pelajaran",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.slate700)),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (val) {
                    // if (errorText != null)
                    //   setModalState(
                    //       () => errorText = null); // Hilangkan error pas ngetik
                  },
                  decoration: InputDecoration(
                    hintText: "Contoh: Matematika Lanjut",
                    errorText:
                        errorText, // Tampilkan error merah di bawah input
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
              onPressed: () async {
                // VALIDASI: Cegah submit kalau kosong
                if (nameCtrl.text.trim().isEmpty) {
                  setModalState(() =>
                      errorText = "Nama mata pelajaran tidak boleh kosong!");
                  return;
                }

                if (isEdit) {
                  await updateSubject(existingData.id!, nameCtrl.text);
                } else {
                  await addSubject(nameCtrl.text);
                }
                await fetchSubjects();

                Navigator.pop(Get.context!);
              },
              icon:
                  const Icon(Icons.save_rounded, color: Colors.white, size: 18),
              label: const Text("Simpan Data",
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

  void showDeleteConfirmModal(int id, String name) {
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(32),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.red.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.red, size: 48),
              ),
              const SizedBox(height: 24),
              const Text("Hapus Mata Pelajaran?",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate800),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                      color: AppColors.slate500, fontSize: 14, height: 1.5),
                  children: [
                    const TextSpan(text: "Anda yakin ingin menghapus "),
                    TextSpan(
                        text: "\"$name\"",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate800)),
                    const TextSpan(
                        text:
                            "?\nTindakan ini dapat memengaruhi jadwal kelas yang sudah dibuat."),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.slate300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text("Batal",
                          style: TextStyle(
                              color: AppColors.slate600,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await deleteSubject(id, name);

                        Navigator.pop(Get.context!);
                        Get.snackbar("Berhasil", "Data berhasil dihapus.",
                            backgroundColor: const Color(0xFFDCFCE7),
                            colorText: const Color(0xFF15803D));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text("Ya, Hapus",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // 3. CREATE (Tambah Matkul)
  // =======================================================
  Future<bool> addSubject(String name) async {
    try {
      final int? schoolId = authC.schoolId.value;

      // Cek duplikasi (Opsional, tapi bagus biar admin gak dobel input)
      bool isDuplicate = listSubject.any(
          (sub) => sub.subject.toString().toLowerCase() == name.toLowerCase());
      if (isDuplicate) {
        Get.snackbar("Gagal", "Mata pelajaran '$name' sudah ada di daftar!",
            backgroundColor: const Color(0xFFFEF08A),
            colorText: const Color(0xFF854D0E));
        return false;
      }

      await supabase.from('subjects').insert({
        'school_id': schoolId,
        'name': name,
      });

      await fetchSubjects(); // Refresh UI
      Get.snackbar("Sukses", "Mata pelajaran $name berhasil ditambahkan.",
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
  // 4. UPDATE (Edit Nama Matkul)
  // =======================================================
  Future<bool> updateSubject(int id, String newName) async {
    try {
      // // Cek duplikasi juga saat edit
      // bool isDuplicate = listSubject.any((sub) =>
      //     sub.id != id &&
      //     sub.subject.toString().toLowerCase() == newName.toLowerCase());
      // if (isDuplicate) {
      //   Get.snackbar("Gagal", "Nama '$newName' sudah dipakai pelajaran lain!",
      //       backgroundColor: const Color(0xFFFEF08A),
      //       colorText: const Color(0xFF854D0E));
      //   return false;
      // }

      await supabase.from('subjects').update({
        'name': newName,
      }).eq('id', id);

      await fetchSubjects(); // Refresh UI
      Get.snackbar("Berhasil", "Data berhasil diperbarui.",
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
  // 5. DELETE (Hapus Matkul)
  // =======================================================
  Future<bool> deleteSubject(int id, String name) async {
    try {
      final res = await supabase
          .from('subjects')
          .delete()
          .eq('id', id)
          .select(); // penting kalau mau cek hasil delete

      if (res.isEmpty) {
        Get.snackbar(
          "Gagal Hapus",
          "Data pelajaran tidak ditemukan.",
        );
        return false;
      }

      listSubject.removeWhere((e) => e.id == id);
      filteredSubjects.removeWhere((e) => e.id == id);

      Get.snackbar(
        "Berhasil",
        "Pelajaran $name berhasil dihapus.",
      );

      return true;
    } catch (e) {
      final errorMsg = e.toString();

      if (errorMsg.contains('violates foreign key constraint')) {
        Get.snackbar(
          "Tidak Bisa Dihapus",
          "Pelajaran '$name' masih dipakai di jadwal.",
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          "Error",
          errorMsg,
        );
      }

      return false;
    }
  }
}
