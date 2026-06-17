import 'dart:convert';
import 'dart:developer';

import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:dahsboard_admin_edulog/model/TeacherModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/AcademicModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/ScheduleModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart'; // Sesuaikan path-nya

class ScheduleController extends GetxController {
  final supabase = Supabase.instance.client;

  // Karena EduLog multi-tenant, kita ambil school_id dari AuthController
  final authC = Get.find<AuthController>();

  // --- OBSERVABLES (State UI) ---
  var isLoadingInitial = true.obs;
  var isLoadingSchedules = false.obs;

  // Master Data
  var academicYears = <Map<String, dynamic>>[].obs;
  // var classes = <Map<String, dynamic>>[].obs;

  RxList<AcademicModel> listAcademic = <AcademicModel>[].obs;
  RxList<ClassesModel> classes = <ClassesModel>[].obs;
  RxList<SubjectModel> listSubject = <SubjectModel>[].obs;
  RxList<TeacherModel> listTeacher = <TeacherModel>[].obs;
  RxList<ScheduleModel> listSchedule = <ScheduleModel>[].obs;

  Rx<AcademicModel?> selectedTahunAjaran = Rx<AcademicModel?>(null);
  Rx<ClassesModel?> selectedClass = Rx<ClassesModel?>(null);
  Rx<SubjectModel?> selectedSubject = Rx<SubjectModel?>(null);
  Rx<TeacherModel?> selectedTeacher = Rx<TeacherModel?>(null);
  RxString selectedDay = "Senin".obs;
  // RxnString selectedSubject = RxnString();

  var teachers = <Map<String, dynamic>>[].obs;
  var subjects = <Map<String, dynamic>>[].obs;

  // Data Jadwal Hasil Query
  var schedules = <Map<String, dynamic>>[].obs;

  // Filter Selection
  var selectedAcademicYearId = Rxn<int>();
  var selectedClassId = Rxn<int>();

  @override
  void onInit() {
    super.onInit();
    // Langsung tembak 4 master data saat menu Jadwal dibuka
    fetchInitialData();
  }

  // =======================================================
  // 1. FETCH MASTER DATA (Tahun Ajaran, Kelas, Guru, Matkul)
  // =======================================================
  Future<void> fetchInitialData() async {
    try {
      isLoadingInitial(true);

      // Pastikan school_id sudah ada
      final int? schoolId = authC.schoolId.value;
      if (schoolId == null) throw Exception("School ID tidak ditemukan!");

      // Tembak 4 query secara paralel (Future.wait) agar performa ngebut!
      final responses = await Future.wait([
        supabase
            .from('academic_years')
            .select()
            .eq('school_id', schoolId)
            .order('id', ascending: false),

        supabase
            .from('classes')
            .select('id, name, level')
            .eq('school_id', schoolId)
            .eq('is_active', true)
            .order('level', ascending: true),
        // INGAT: Di tabel teachers pakai 'fullname' bukan 'name'
        supabase
            .from('teachers')
            .select('id, fullname, nip')
            .eq('school_id', schoolId)
            .eq('is_active', true)
            .order('fullname', ascending: true),
        supabase
            .from('subjects')
            .select('id, name')
            .eq('school_id', schoolId)
            .order('name', ascending: true),
      ]);

      print("asd " + responses[2].toString());

      for (var element in responses[0]) {
        listAcademic.add(AcademicModel(
            id: element['id'],
            schoolId: element['school_id'],
            nama: element['name'],
            semester: element['semester'],
            isActive: element['is_active']));
      }

      for (var element in responses[1]) {
        classes.add(ClassesModel(
            id: element['id'],
            idSchool: element['school_id'],
            name: element['name'],
            level: element['level'],
            major: element['major']));
      }

      for (var element in responses[3]) {
        listSubject
            .add(SubjectModel(id: element['id'], subject: element['name']));
      }

      for (var element in responses[2]) {
        listTeacher.add(TeacherModel(
            id: element['id'],
            name: element['fullname'],
            nip: element['nip'] ?? "-",
            phoneNumber: element['phone_number'] ?? "-",
            isActive: element['is_active'] ?? true,
            idSchool: element['school_id'],
            gender: element['gender'] ?? "-",
            matkul: element['course'] ?? "-",
            email: element['email'] ?? "-"));
      }

      if (listAcademic.isNotEmpty) {
        selectedTahunAjaran.value = listAcademic.first;
      }

      if (classes.isNotEmpty) {
        selectedClass.value = classes.first;
      }

      if (listSubject.isNotEmpty) {
        selectedSubject.value = listSubject.first;
      }

      if (listTeacher.isNotEmpty) {
        selectedTeacher.value = listTeacher.first;
      }

      await fetchSchedules();
      // Langsung eksekusi tarik jadwal setelah master data lengkap
      if (selectedTahunAjaran.value != null && selectedClass.value != null) {}
    } catch (e) {
      Get.snackbar("Error Data Master", e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoadingInitial(false);
    }
  }

  // =======================================================
  // 2. FETCH SCHEDULES (Berdasarkan Kelas & Tahun Ajaran)
  // =======================================================
  Future<void> fetchSchedules() async {
    try {
      isLoadingSchedules(true);
      final int? schoolId = authC.schoolId.value;

      listSchedule.clear();

      final data = await supabase
          .from('schedules')
          .select('''
            id,school_id,academic_year_id,subject_id,class_id, day_of_week, start_time, end_time, subject_id, teacher_id,
            subjects (name),
            teachers (fullname)
          ''')
          .eq('school_id', schoolId!)
          .eq('academic_year_id', selectedTahunAjaran.value!.id)
          .eq('class_id', selectedClass.value!.id);

      for (var element in data) {
        listSchedule.add(ScheduleModel(
          id: element['id'],
          schoolId: element['school_id'],
          academicYearId: element['academic_year_id'],
          teacherId: element['teacher_id'],
          teacher: element['teachers']['fullname'],
          subject: element['subjects']['name'],
          subjectId: element['subject_id'],
          classId: element['class_id'],
          day: element['day_of_week'],
          startTime: element['start_time'],
          endTime: element['end_time'],
        ));
      }
    } catch (e) {
      Get.snackbar("Error Tarik Jadwal", e.toString());
      rethrow;
    } finally {
      isLoadingSchedules(false);
    }
  }

  // =======================================================
  // 3. INSERT JADWAL BARU (Flutter Query Langsung)
  // =======================================================
  Future<bool> addSchedule({
    required String startTime,
    required String endTime,
  }) async {
    try {
      final int? schoolId = authC.schoolId.value;

      await supabase.from('schedules').insert({
        'school_id': schoolId,
        'academic_year_id': selectedTahunAjaran.value!.id,
        'class_id': selectedClass.value!.id,
        'day_of_week': selectedDay.value,
        'start_time': '$startTime:00', // Format ke time (HH:mm:ss)
        'end_time': '$endTime:00',
        'subject_id': selectedSubject.value!.id,
        'teacher_id': selectedTeacher.value!.id,
      });

      // Refresh list jadwal setelah insert sukses
      await fetchSchedules();
      return true;
    } catch (e) {
      Get.snackbar("Gagal Simpan", "Terjadi kesalahan: ${e.toString()}");
      return false;
    }
  }

  // =======================================================
  // 4. UPDATE JADWAL
  // =======================================================
  Future<bool> updateSchedule({
    required int id,
    required String startTime,
    required String endTime,
  }) async {
    try {
      await supabase.from('schedules').update({
        'day_of_week': selectedDay.value,
        'start_time': startTime,
        'end_time': endTime,
        'subject_id': selectedSubject.value!.id,
        'teacher_id': selectedTeacher.value!.id,
      }).eq('id', id);

      await fetchSchedules(); // Refresh
      return true;
    } catch (e) {
      Get.snackbar("Gagal Update", "Terjadi kesalahan: ${e.toString()}");
      return false;
    }
  }

  // =======================================================
  // 5. DELETE JADWAL
  // =======================================================
  Future<bool> deleteSchedule(int scheduleId) async {
    try {
      await supabase.from('schedules').delete().eq('id', scheduleId);

      // Hapus langsung dari state UI biar gak perlu nunggu loading fetch ulang
      schedules.removeWhere((item) => item['id'] == scheduleId);
      return true;
    } catch (e) {
      Get.snackbar("Gagal Hapus", "Terjadi kesalahan: ${e.toString()}");
      return false;
    }
  }
}
