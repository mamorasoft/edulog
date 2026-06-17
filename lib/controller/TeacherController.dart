import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/TeacherModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  var isLoading = false.obs;

  // Data List
  RxList<TeacherModel> listTeacher = <TeacherModel>[].obs;

  RxList<SubjectModel> listSubject = RxList();
  RxList<SubjectModel> allSubject = RxList();

  List<DropdownMenuItem> itemSubject = [];

  // Filter & Search State
  var searchKeyword = ''.obs;
  var filterMapel = 'Semua Mapel'.obs;

  // Pagination State
  var currentPage = 1.obs;
  var itemsPerPage = 10;

  // Form Controllers
  final name = TextEditingController();
  final nip = TextEditingController();
  final noHp = TextEditingController();

  Rxn<SubjectModel> selectedMatkul = Rxn<SubjectModel>();
  Rxn<SubjectModel> selectedMatkulFilter = Rxn<SubjectModel>();
  RxnString currentGender = RxnString();

  @override
  void onInit() { 
    super.onInit();
    // Pastikan schoolId ready
    if (authC.schoolId.value != 0) {
      getTeachers();
      fetchSubjects();
    } else {
      Future.delayed(const Duration(seconds: 1), () => getTeachers());
    }
  }

  // --- GETTER UNTUK FILTER & PAGINATION ---
  List<TeacherModel> get filteredList {
    // 1. Filter dasar (Search & Mapel)
    var list = listTeacher.where((t) {
      bool matchSearch = (t.name ?? '')
              .toLowerCase()
              .contains(searchKeyword.value.toLowerCase()) ||
          (t.nip ?? '').contains(searchKeyword.value);
      bool matchMapel =
          filterMapel.value == "Semua Mapel" || t.matkul == filterMapel.value;

      return matchSearch && matchMapel;
    }).toList();

    return list;
  }

  List<TeacherModel> get paginatedList {
    // 2. Potong list untuk pagination
    int start = (currentPage.value - 1) * itemsPerPage;
    int end = start + itemsPerPage;
    var list = filteredList;

    if (start >= list.length) return [];
    if (end > list.length) end = list.length;

    return list.sublist(start, end);
  }

  int get totalPages => (filteredList.length / itemsPerPage).ceil();

  // --- ACTIONS ---

  void nextPage() {
    if (currentPage.value < totalPages) currentPage.value++;
  }

  void prevPage() {
    if (currentPage.value > 1) currentPage.value--;
  }

  void clearInputs() {
    name.clear();
    nip.clear();
    noHp.clear();
    currentGender.value = null;
    selectedMatkul.value = null;
  }

  Future<void> getTeachers() async {
    try {
      isLoading(true);
      final response = await supabase
          .from('teachers')
          .select()
          // .eq('school_id', authC.schoolId.value)
          .order('fullname', ascending: true);

      listTeacher.clear();

      if (response != null) {
        for (var element in response) {
          listTeacher.add(TeacherModel(
              id: element['id'], // Pastikan ID diambil untuk update/delete
              name: element['fullname'],
              nip: element['nip'] ?? "-",
              phoneNumber: element['phone_number'] ?? "-",
              isActive: element['is_active'] ?? true,
              idSchool: element['school_id'],
              gender: element['gender'] ?? "-",
              matkul: element['course'] ?? "-",
              email: element['email'] ?? "-"));
        }
      }
      // Reset page ke 1 setiap fetch baru
      currentPage.value = 1;
    } catch (e) {
      debugPrint("Error Fetch Teachers: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSubjects() async {
    try {
      isLoading(true);

      listSubject.clear();
      final int? schoolId = authC.schoolId.value;
      if (schoolId == null) {
        throw Exception("Sesi tidak valid. School ID kosong.");
      }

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
        allSubject
            .add(SubjectModel(id: element['id'], subject: element['name']));
      }
    } catch (e) {
      Get.snackbar("Error Data", "Gagal memuat mata pelajaran: ${e.toString()}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
    } finally {
      isLoading(false);
    }
  }

  Future<void> addTeacher() async {
    if (name.text.isEmpty || nip.text.isEmpty) {
      Get.snackbar("Error", "Nama dan NIP wajib diisi",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    try {
      isLoading(true);
      Map<String, dynamic> params = {
        "school_id": authC.schoolId.value,
        "nama": name.text,
        "nik": nip.text,
        "course": selectedMatkul.value!.subject ,
        "phone_number": noHp.text,
        "gender": currentGender.value ?? "L",
        "role": "teacher"
      };

      final response =
          await supabase.functions.invoke('create-students', body: params);

      print("cuk " + response.data.toString());

      // await supabase.from('teachers').insert(params);
      if (!response.data['ok']) {
        Get.snackbar("Sukses", "Data guru berhasil ditambahkan",
            backgroundColor: AppColors.green600, colorText: Colors.white);

        return;
      }

      // Refresh data
      await getTeachers();
      Get.back(); // Tutup dialog
      Get.snackbar("Sukses", "Data guru berhasil ditambahkan",
          backgroundColor: AppColors.green600, colorText: Colors.white);
      clearInputs();
    } catch (e) {
      debugPrint("Error Add Teacher: $e");
      Get.snackbar("Gagal", "Terjadi kesalahan sistem",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteTeacher(int id) async {
    try {
      isLoading(true);
      await supabase.from('teachers').delete().eq('id', id);
      await getTeachers();
      Get.snackbar("Sukses", "Data guru dihapus",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", "Gagal menghapus data",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  // --- DIALOGS ---

  void showAddTeacherDialog(BuildContext context) {
    clearInputs(); // Bersihkan input sebelum buka dialog
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: Colors.white,
            child: Container(
              width: 600,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tambah Guru Baru",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate800)),
                      IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close,
                              color: AppColors.slate400))
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                          child: _buildTextField("Nama Lengkap & Gelar",
                              "Contoh: Budi Santoso, S.Pd",
                              controller: name)),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _buildTextField("NIP / ID Guru", "1985xxxxxx",
                              controller: nip)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                          child: _buildDropdownField(
                              "Mata Pelajaran Utama", "Pilih Mapel")),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _buildTextField(
                              "No. Handphone (WA)", "0812xxxxxx",
                              controller: noHp)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text("Jenis Kelamin",
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slate700)),
                  const SizedBox(height: 8),
                  _buildRadioOption(),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: Obx(() => ElevatedButton(
                          onPressed:
                              isLoading.value ? null : () => addTeacher(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.blue600,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text("Simpan Data Guru",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        )),
                  )
                ],
              ),
            ),
          );
        });
  }

  Widget _buildTextField(String label, String hint,
      {required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.slate700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.slate300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: AppColors.slate400, fontSize: 14),
              border: InputBorder.none,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDropdownField(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.slate700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.slate300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: Obx(() {
              return DropdownButton<SubjectModel>(
                  isExpanded: true,
                  value: selectedMatkul.value,
                  hint: Text(hint,
                      style: const TextStyle(
                          color: AppColors.slate400, fontSize: 14)),
                  items: listSubject
                      .map((e) => DropdownMenuItem<SubjectModel>(
                            value: e,
                            child: Text(e.subject ?? "-"),
                          ))
                      .toList(),
                  onChanged: (SubjectModel? val) {
                    selectedMatkul.value = val;
                  });
            }),
          ),
        )
      ],
    );
  }

  Widget _buildRadioOption() {
    return Obx(() {
      return Row(
        children: [
          Expanded(
            child: RadioListTile<String>(
              title: const Text('Laki-laki', style: TextStyle(fontSize: 14)),
              value: 'L',
              groupValue: currentGender.value,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.blue600,
              onChanged: (val) => currentGender.value = val,
            ),
          ),
          Expanded(
            child: RadioListTile<String>(
              title: const Text('Perempuan', style: TextStyle(fontSize: 14)),
              value: 'P',
              groupValue: currentGender.value,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.blue600,
              onChanged: (val) => currentGender.value = val,
            ),
          ),
        ],
      );
    });
  }
}
