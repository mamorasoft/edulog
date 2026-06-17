import 'dart:ui';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart'; // Sesuaikan path-nya

class TeachingJournalController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // --- OBSERVABLES (STATE UI) ---
  var isLoadingJournals = false.obs;
  var isLoadingDetails = false.obs;
  var isSavingCorrection = false.obs;

  // State Filter
  var selectedDate = DateTime.now().obs;
  var selectedAcademicYearId = Rxn<int>();
  var selectedTeacherId = Rxn<int>(); // null = Semua Guru

  // Data Master untuk Dropdown Filter
  var academicYears = <Map<String, dynamic>>[].obs;
  var teachers = <Map<String, dynamic>>[].obs;

  // Data Utama (List Jurnal di Tabel)
  var journals = <Map<String, dynamic>>[].obs;

  // Data Detail Siswa (Untuk Modal Popup)
  var sessionStudents = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialFilters();
  }

  // =======================================================
  // 1. LOAD MASTER FILTER (Tahun Ajaran & Guru)
  // =======================================================
  Future<void> _loadInitialFilters() async {
    try {
      final int? schoolId = authC.schoolId.value;
      if (schoolId == null) throw Exception("School ID tidak valid.");

      final responses = await Future.wait([
        supabase
            .from('academic_years')
            .select('id, name, semester, is_active')
            .eq('school_id', schoolId)
            .order('id', ascending: false),
        supabase
            .from('teachers')
            .select('id, fullname')
            .eq('school_id', schoolId)
            .eq('is_active', true)
            .order('fullname', ascending: true),
      ]);

      academicYears.assignAll(List<Map<String, dynamic>>.from(responses[0]));

      // Tambahkan opsi "Semua Guru" di index 0 untuk filter
      List<Map<String, dynamic>> teacherList = [
        {'id': null, 'fullname': 'Semua Guru'}
      ];
      teacherList.addAll(List<Map<String, dynamic>>.from(responses[1]));
      teachers.assignAll(teacherList);

      // Set default Tahun Ajaran aktif
      if (academicYears.isNotEmpty) {
        var activeYear = academicYears.firstWhere((y) => y['is_active'] == true,
            orElse: () => academicYears[0]);
        selectedAcademicYearId.value = activeYear['id'];
      }

      // Langsung tarik data jurnal hari ini
      await fetchJournals();
    } catch (e) {
      Get.snackbar("Error Filter", "Gagal memuat data filter: $e",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
    }
  }

  // =======================================================
  // 2. FETCH JOURNALS (Tarik Data Jurnal Utama)
  // =======================================================
  Future<void> fetchJournals() async {
    if (selectedAcademicYearId.value == null) return;

    try {
      isLoadingJournals(true);
      final int? schoolId = authC.schoolId.value;

      // Format tanggal untuk query ke PostgREST (yyyy-MM-dd)
      String dateFilter =
          "${selectedDate.value.year}-${selectedDate.value.month.toString().padLeft(2, '0')}-${selectedDate.value.day.toString().padLeft(2, '0')}";

      // QUERY SAKTI: Join 6 Tabel sekaligus + Tarik log absen untuk hitung persentase!
      var query = supabase.from('subject_attendance_sessions').select('''
            id, date_log, material,
            schedules (
              academic_year_id,
              start_time, end_time,
              classes (name),
              subjects (name),
              teachers (id, fullname)
            ),
            subject_attendance_logs (status)
          ''').eq('school_id', schoolId!).eq('date_log', dateFilter);

      final response = await query;

      // Filter Data secara lokal untuk 'Tahun Ajaran' dan 'Guru'
      // (Karena filter nested inner join di supabase-flutter agar rumit)
      List<Map<String, dynamic>> mappedData = [];

      for (var item in (response as List)) {
        var schedule = item['schedules'];

        // Lewati jika tahun ajaran tidak cocok
        if (schedule['academic_year_id'] != selectedAcademicYearId.value)
          continue;

        // Lewati jika filter guru aktif dan tidak cocok
        if (selectedTeacherId.value != null &&
            schedule['teachers']['id'] != selectedTeacherId.value) continue;

        // Hitung Persentase Kehadiran
        List logs = item['subject_attendance_logs'] ?? [];
        int totalSiswa = logs.length;
        int hadirCount = logs.where((log) => log['status'] == 'HADIR').length;
        String attendanceRate = totalSiswa > 0
            ? "${((hadirCount / totalSiswa) * 100).toStringAsFixed(0)}%"
            : "0%";

        mappedData.add({
          'id': item['id'], // Ini ID session
          'time':
              "${(schedule['start_time'] as String).substring(0, 5)} - ${(schedule['end_time'] as String).substring(0, 5)}",
          'class': schedule['classes']['name'],
          'subject': schedule['subjects']['name'],
          'teacher': schedule['teachers']['fullname'],
          'materi': item['material'] ?? 'Tidak ada catatan materi.',
          'attendance_rate': attendanceRate,
          'status':
              'Selesai', // Kalau sudah ada di session berarti guru udah ngisi
        });
      }

      journals.assignAll(mappedData);
    } catch (e) {
      Get.snackbar("Error Data", "Gagal memuat jurnal: ${e.toString()}",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
    } finally {
      isLoadingJournals(false);
    }
  }

  // =======================================================
  // 3. FETCH SESSION DETAILS (Tarik Murid untuk Modal)
  // =======================================================
  Future<void> fetchSessionDetails(int sessionId) async {
    try {
      isLoadingDetails(true);
      sessionStudents.clear(); // Kosongkan data sebelumnya

      // Tarik log absen di sesi ini, join ke tabel students untuk dapat nama dan NISN
      final response = await supabase.from('subject_attendance_logs').select('''
            id, status, notes,
            students (id, fullname, nisn)
          ''').eq('session_id', sessionId);

      // Mapping data untuk UI
      List<Map<String, dynamic>> mappedStudents = (response as List).map((log) {
        return {
          'log_id': log['id'], // Butuh log_id untuk update koreksi nanti
          'student_id': log['students']['id'],
          'nisn': log['students']['nisn'],
          'name': log['students']['fullname'],
          'status': log['status'], // 'HADIR', 'ALPHA', dll
        };
      }).toList();

      // Sortir berdasarkan nama abjad (A-Z)
      mappedStudents.sort((a, b) => a['name'].compareTo(b['name']));

      sessionStudents.assignAll(mappedStudents);
    } catch (e) {
      Get.snackbar("Error Detail", "Gagal memuat data siswa: ${e.toString()}",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
    } finally {
      isLoadingDetails(false);
    }
  }

  // =======================================================
  // 4. SAVE CORRECTIONS (Bulk Update Data Absen)
  // =======================================================
  // Fungsi ini dipanggil ketika Admin klik "Simpan Koreksi" di UI
  Future<bool> saveCorrections(
      List<Map<String, dynamic>> updatedStudents) async {
    try {
      isSavingCorrection(true);

      // Siapkan list data untuk Bulk Update (Upsert)
      List<Map<String, dynamic>> recordsToUpdate = updatedStudents.map((s) {
        return {
          'id': s['log_id'], // Primary key yang mau diupdate
          'status': s['status'],
          'updated_at': DateTime.now().toIso8601String(),
        };
      }).toList();

      // Upsert: Kalau ID ada, dia update. Ini cara tercepat di Supabase.
      await supabase.from('subject_attendance_logs').upsert(recordsToUpdate);

      // Refresh data jurnal utama supaya persentase kehadiran (%) di tabel depan ikut berubah
      await fetchJournals();

      Get.snackbar(
          "Koreksi Berhasil", "Data presensi telah diperbarui di sistem.",
          backgroundColor: const Color(0xFFDCFCE7),
          colorText: const Color(0xFF15803D),
          snackPosition: SnackPosition.TOP);
      return true;
    } catch (e) {
      Get.snackbar("Gagal Simpan",
          "Terjadi kesalahan saat menyimpan koreksi: ${e.toString()}",
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFFB91C1C));
      return false;
    } finally {
      isSavingCorrection(false);
    }
  }
}
