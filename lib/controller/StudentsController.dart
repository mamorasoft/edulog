import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:dahsboard_admin_edulog/model/StudentsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // Status & State
  var isLoading = false.obs;
  RxList<StudentsModel> dataSiswa = <StudentsModel>[].obs;
  RxList<ClassesModel> classes = <ClassesModel>[].obs;

  final selectedClass = Rxn<ClassesModel>();
  final selectedClassAdd = Rxn<ClassesModel>();
  RxnString currentGender = RxnString();

  RxnString messageApi = RxnString();
  RxnString errorMsg = RxnString();

  // Text Controllers
  final nama = TextEditingController();
  final nisn = TextEditingController();
  final kelas = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Pastikan schoolId ada sebelum fetch
    if (authC.schoolId.value != 0) {
      getListStudents();
      fetchClasses();
    } else {
      // Retry atau tunggu sebentar jika auth belum siap (optional handling)
      Future.delayed(const Duration(seconds: 1), () => getListStudents());
    }
  }

  // --- ACTIONS ---

  void clearInputs() {
    nama.clear();
    nisn.clear();
    kelas.clear();
    currentGender.value = null;
  }

  Future<void> getListStudents() async {
    try {
      isLoading(true);
      final response = await supabase
          .from('students')
          .select()
          // .eq('school_id', authC.schoolId.value)
          .order('full_name', ascending: true); // Urutkan nama

      dataSiswa.clear();

      if (response != null) {
        // Mapping manual sesuai struktur tabel DB -> Model
        // Pastikan nama kolom DB sesuai: full_name, nis, class_name, dll.
        for (var element in response) {
          dataSiswa.add(StudentsModel(
              // Jika StudentsModel punya properti ID, tambahkan disini: id: element['id'],
              nama: element['full_name'],
              nisn: element['nis'],
              classId: element['class_id'],
              className: element['class_name'],
              gender: element['gender'] ?? "L",
              nomorHp: element['nomor_hp'],
              photo: element['photo_profile']));
        }
      }
    } catch (e) {
      debugPrint("Error Fetch Students: $e");
      Get.snackbar("Error", "Gagal memuat data siswa",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchClasses() async {
    try {
      isLoading(true);

      // Ambil School ID dari AuthController (Sangat Penting untuk Keamanan Data)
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
      Get.snackbar("Gagal", "Terjadi kesalahan saat melakukan koneksi",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<bool> addStudent() async {
    if (nama.text.isEmpty ||
        nisn.text.isEmpty ||
        selectedClassAdd.value == null) {
      Get.snackbar("Peringatan", "Semua data wajib diisi!",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }

    try {
      isLoading(true);
      final param = {
        "nik": nisn.text,
        "nama": nama.text,
        "class_id": selectedClassAdd.value!.id,
        "class_name": selectedClassAdd.value!.name,
        "school_id": authC.schoolId.value,
        "gender": currentGender.value,
        "role": "student"
      };

      final response =
          await supabase.functions.invoke('create-students', body: param);

      if (!response.data['ok']) {
        errorMsg.value = response.data['error'];
        return false;
      }
      messageApi.value = response.data['message'];

      return true;
    } catch (e) {
      debugPrint("Error Add Student: $e");
      Get.snackbar("Gagal", "Terjadi kesalahan saat menambah siswa",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    } finally {
      isLoading(false);
    }
  }

  // Menggunakan NISN lama sebagai kunci update (asumsi NISN unik/Primary Key Logic)
  // Idealnya menggunakan ID (UUID), tapi jika Model tidak punya ID, kita pakai NISN.
  Future<bool> updateStudent(String oldNis) async {
    try {
      isLoading(true);
      final param = {
        "nis": nisn.text,
        "full_name": nama.text,
        "class_id": selectedClassAdd.value!.id,
        "class_name": selectedClassAdd.value!.name,
        "gender": currentGender.value,
      };

      await supabase
          .from('students')
          .update(param)
          // .eq('school_id', authC.schoolId.value)
          .eq('nis', oldNis); // Update berdasarkan NISN lama

      return true;
    } catch (e) {
      debugPrint("Error Update Student: $e");
      Get.snackbar("Gagal", "Gagal memperbarui data siswa",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> resetDevice(String targetNis) async {
    try {
      isLoading(true);
      // Menghapus nomor HP & device ID (jika ada kolom device_id)
      await supabase.from('students').update({'nomor_hp': null}) // Set null
          // .eq('school_id', authC.schoolId.value)
          .eq('nis', targetNis);

      await getListStudents(); // Refresh list
      Get.snackbar("Sukses", "Device ID berhasil di-reset",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      debugPrint("Error Reset Device: $e");
      Get.snackbar("Gagal", "Gagal mereset device",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  // --- DIALOGS ---

  /// Function untuk menampilkan dialog Add / Edit
  /// Jika [studentData] diisi, maka mode EDIT. Jika null, mode ADD.
  void showAddStudentDialog(BuildContext context,
      {StudentsModel? studentData}) {
    bool isEdit = studentData != null;
    String oldNis = "";

    if (isEdit) {
      nama.text = studentData.nama ?? "";
      nisn.text = studentData.nisn ?? "";
      kelas.text = studentData.className ?? "";
      currentGender.value = studentData.gender;
      selectedClassAdd.value = classes.firstWhereOrNull(
        (c) => c.id == studentData.classId,
      );

      oldNis = studentData.nisn ?? "";

      print("cuk cu " + selectedClassAdd.value!.id.toString());
    } else {
      clearInputs();
    }

    showDialog(
        context: context,
        barrierDismissible: false, // User harus klik close/simpan
        builder: (context) {
          return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              backgroundColor: Colors.white,
              child: Container(
                width: 500,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? "Edit Data Siswa" : "Tambah Siswa Baru",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate800,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Get.back();
                            clearInputs();
                          },
                          icon: const Icon(Icons.close,
                              color: AppColors.slate400),
                        )
                      ],
                    ),

                    const SizedBox(height: 24),

                    /// NAMA
                    _buildTextField(
                      "Nama Lengkap",
                      "Contoh: Ahmad Fauzi",
                      controller: nama,
                    ),

                    const SizedBox(height: 16),

                    /// NISN + KELAS
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            "NISN",
                            "005xxxxxx",
                            controller: nisn,
                            enabled: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Obx(() {
                          return Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Kelas",
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.slate700)),
                                const SizedBox(height: 8),
                                Container(
                                  height: 58,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border:
                                        Border.all(color: AppColors.slate300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<ClassesModel>(
                                      value: selectedClassAdd.value,
                                      hint: const Text(
                                        "Pilih Kelas",
                                        style: TextStyle(
                                            color: AppColors.slate400),
                                      ),
                                      isExpanded: true,
                                      icon: const Icon(
                                          Icons.keyboard_arrow_down,
                                          color: AppColors.slate500),
                                      onChanged: (val) {
                                        selectedClassAdd.value = val;
                                      },
                                      items: classes.map((kelas) {
                                        final label =
                                            "${kelas.level} • ${kelas.name}";

                                        return DropdownMenuItem(
                                          value: kelas,
                                          child: Text(
                                            label,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppColors.slate700,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// JENIS KELAMIN
                    const Text(
                      "Jenis Kelamin",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate700,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: _buildRadioOption(),
                    ),

                    const SizedBox(height: 32),

                    /// BUTTON
                    Obx(() {
                      return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isLoading.value
                              ? null
                              : () async {
                                  bool success = false;

                                  if (isEdit) {
                                    success = await updateStudent(oldNis);
                                  } else {
                                    success = await addStudent();
                                  }

                                  if (!success) {
                                    Get.snackbar(
                                      "Gagal",
                                      errorMsg.value ?? "-",
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }

                                  await getListStudents();
                                  Get.back();

                                  Get.snackbar(
                                    "Berhasil",
                                    isEdit
                                        ? "Data berhasil diperbarui"
                                        : "Siswa berhasil ditambahkan",
                                    backgroundColor: AppColors.green600,
                                    colorText: Colors.white,
                                  );

                                  clearInputs();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.blue600,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            disabledBackgroundColor:
                                AppColors.blue600.withOpacity(0.6),
                            elevation: 0,
                          ),
                          child: isLoading.value
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  isEdit
                                      ? "Simpan Perubahan"
                                      : "Simpan Data Siswa",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      );
                    }),
                  ],
                ),
              ));
        });
  }

  Widget _buildRadioOption() {
    return Obx(() {
      return Row(
        // Ubah ke Row agar lebih hemat tempat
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

  Widget _buildTextField(String label, String hint,
      {bool isDropdown = false,
      TextEditingController? controller,
      bool enabled = true}) {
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
          padding: EdgeInsets.symmetric(
              horizontal: 12, vertical: isDropdown ? 0 : 4),
          decoration: BoxDecoration(
            color: enabled ? Colors.white : AppColors.slate50,
            border: Border.all(color: AppColors.slate300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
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
}
