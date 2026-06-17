import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/model/NotificationsModel.dart';
import 'package:dahsboard_admin_edulog/model/StudentsModel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PengumumanController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  var isLoading = false.obs;
  var isPressed = false.obs;

  // --- STATE FORM ---
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  
  RxString targetType = 'all'.obs; // Options: 'all', 'class', 'student'
  RxString selectedCategory = 'Akademik'.obs;
  
  // File Picker
  final Rxn<PlatformFile> pickedFile = Rxn<PlatformFile>();
  String? attachmentName;

  // --- CLASS & STUDENT SELECTION ---
  // Menggunakan RxList agar dropdown update otomatis saat data ditarik
  RxList<String> classes = <String>[].obs; 
  RxnString selectedClass = RxnString(); // Variabel untuk menyimpan kelas yang dipilih

  RxList<StudentsModel> listStudents = RxList<StudentsModel>();
  
  // Untuk Search & Select Siswa
  RxList<StudentsModel> selectedStudents = RxList();
  RxList<String> currentStudents = RxList(); // ID unik untuk logic kirim
  List<String> studentIds = []; // ID bersih untuk dikirim ke DB
  final TextEditingController studentSearchController = TextEditingController();

  // --- HISTORY NOTIFIKASI ---
  RxList<NotificationsModel> listNotif = RxList<NotificationsModel>();

  // Kategori Statis
  final List<String> categories = [
    "Akademik",
    "Libur",
    "Penting",
  ];

  @override
  void onInit() {
    super.onInit();
    // Pastikan schoolId ada sebelum fetch
    if (authC.schoolId.value != 0) {
      getClasses(); // Fetch Data Kelas Dinamis
      getSiswa();
      getAllNotif();
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    contentController.dispose();
    studentSearchController.dispose();
    super.onClose();
  }

  // --- FETCH DATA KELAS (DINAMIS) ---
  Future<void> getClasses() async {
    try {
      // Ambil data dari tabel 'classes' berdasarkan school_id
      // Asumsi kolom nama kelas adalah 'name' atau 'class_name'
      // Sesuaikan 'class_name' dengan nama kolom di database Anda
      final response = await supabase
          .from('classes')
          .select('name') 
          // .eq('school_id', authC.schoolId.value)
          .order('name', ascending: true);

      classes.clear();

      if (response != null) {
        for (var element in response) {
          // Masukkan nama kelas ke list observable
          classes.add(element['name'].toString());
        }
      }
    } catch (e) {
      debugPrint("Error Fetch Classes: $e");
    }
  }

  // --- FETCH DATA SISWA ---
  Future<void> getSiswa() async {
    try {
      final response = await supabase
          .from('students')
          .select();
          // .eq('school_id', authC.schoolId.value);

      listStudents.clear();

      if (response != null) {
        for (var element in response) {
          listStudents.add(StudentsModel(
              id: element['id'],
              idSchool: element['school_id'],
              nisn: element['nis'],
              className: element['class_name'],
              nama: element['full_name'],
              photo: element['photo_profile'],
              status: element['is_active']));
        }
      }
    } catch (e) {
      debugPrint("Error Fetch Students: $e");
    }
  }

  // --- FETCH HISTORY NOTIFIKASI ---
  Future<void> getAllNotif() async {
    try {
      isLoading(true);

      final response = await supabase
          .from('notifications')
          .select('*')
          // .eq('school_id', authC.schoolId.value)
          .order('created_at', ascending: false) // Urutkan dari yang terbaru
          .limit(5);

      if (response != null) {
        listNotif.clear();

        for (var element in response) {
          String kategori = "Umum";
          // Mapping kategori ID ke String (sesuaikan dengan logic DB Anda)
          if (element['category'] == 1 || element['category'] == '1') {
            kategori = "Penting";
          } else if (element['category'] == 2 || element['category'] == '2') {
            kategori = "Libur";
          } else if (element['category'] == 3 || element['category'] == '3') {
            kategori = "Akademik";
          }

          listNotif.add(NotificationsModel(
            idNotif: element['id'],
            idSchool: element['school_id'],
            idStudent: element['student_id'],
            title: element['title'],
            subtitle: element['sub_title'],
            category: kategori,
            target: _mapTargetType(element['audience_type']),
            isRead: element['is_read'],
            attachmentUrl: element['attachment_url'],
            createdAt: element['created_at'],
          ));
        }
      }
    } catch (e) {
      debugPrint("Error Fetch Notif: $e");
    } finally {
      isLoading(false);
    }
  }

  String _mapTargetType(String? type) {
    if (type == 'ALL') return "Semua Siswa";
    if (type == 'SELECTED') return "Siswa/Kelas Tertentu";
    return "Terpilih";
  }

  // --- UPLOAD FILE ---
  Future<String?> uploadFile() async {
    final file = pickedFile.value;
    if (file == null) return null;

    try {
      final ext = file.name.split('.').last;
      final fileName =
          "pengumuman/pengumuman_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

      Uint8List fileBytes = file.bytes!;

      await supabase.storage.from('notification-assets').uploadBinary(
            fileName,
            fileBytes,
            fileOptions: const FileOptions(upsert: false),
          );

      final String urlImage =
          supabase.storage.from('notification-assets').getPublicUrl(fileName);

      return urlImage;
    } catch (e) {
      debugPrint("Upload Error: $e");
      return null;
    }
  }

  // --- KIRIM PENGUMUMAN ---
  Future<void> sendAnnouncement() async {
    try {
      isPressed(true);
      
      // Validasi Dasar
      if (titleController.text.isEmpty || contentController.text.isEmpty) {
        Get.snackbar("Gagal", "Judul dan Isi Pengumuman wajib diisi!", 
          backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      // Validasi Target
      if (targetType.value == 'class' && selectedClass.value == null) {
         Get.snackbar("Gagal", "Silakan pilih kelas tujuan!", 
          backgroundColor: Colors.redAccent, colorText: Colors.white);
         return;
      }

      if (targetType.value == 'student' && selectedStudents.isEmpty) {
         Get.snackbar("Gagal", "Pilih minimal satu siswa!", 
          backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      // Mapping Kategori ke ID (Sesuaikan dengan DB)
      String targetCat = "3"; // Default Akademik
      if (selectedCategory.value == "Libur") targetCat = "2";
      if (selectedCategory.value == "Penting") targetCat = "1";

      Map<String, dynamic> params = {
        'title': titleController.text,
        'sub_title': contentController.text,
        'category': targetCat,
        'school_id': authC.schoolId.value,
        'created_at': DateTime.now().toIso8601String(),
        // 'is_read': false,
      };

      // Logic Target Audience
      if (targetType.value == 'all') {
        params['scope_type'] = 'school';
        params['scope_value'] = authC.schoolId.value.toString();
        params['audience_type'] = 'ALL';
      } else if (targetType.value == 'class') {
        params['scope_type'] = 'class';
        params['scope_value'] = selectedClass.value; // Nama kelas
        params['audience_type'] = 'SELECTED';
        // Logic tambahan jika ingin menyimpan list ID siswa dalam kelas tsb bisa ditambahkan disini
      } else if (targetType.value == 'student') {
        params['scope_type'] = 'external'; // external / student
        params['scope_value'] = jsonEncode(currentStudents);
        params['audience_type'] = 'SELECTED';

        // // Ambil ID siswa saja
        studentIds = selectedStudents.map((e) => e.id.toString()).toList();
        params['audience_value'] = jsonEncode(studentIds);
      }

      // Upload File jika ada
      if (pickedFile.value != null) {
        final fileUrl = await uploadFile();
        if (fileUrl != null) {
          params['attachment_url'] = fileUrl;
        }
      }

      // Insert ke Database
      await supabase.from('notifications').insert(params);

      // Reset Form & Refresh Data
      _resetForm();
      await getAllNotif();

      Get.snackbar("Berhasil", "Pengumuman berhasil dikirim!", 
        backgroundColor: Colors.green, colorText: Colors.white);

    } catch (e) {
      debugPrint("Send Error: $e");
      Get.snackbar("Gagal", "Terjadi kesalahan saat mengirim pengumuman.", 
        backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isPressed(false);
    }
  }
  
  void _resetForm() {
    titleController.clear();
    contentController.clear();
    targetType.value = 'all';
    selectedClass.value = null;
    currentStudents.clear();
    studentIds.clear();
    selectedStudents.clear();
    attachmentName = null;
    pickedFile.value = null;
    selectedCategory.value = 'Akademik';
  }

  // --- FUNGSI PICK FILE ---
  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        withData: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      );

      if (result == null) return;

      pickedFile.value = result.files.first;
      log("File picked: ${pickedFile.value!.name} | Size: ${pickedFile.value!.size}");

    } catch (e) {
      log("Error picking file: $e");
    }
  }
}