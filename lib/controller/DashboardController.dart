import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/features/attendance/screens/AttendanceHelper.dart';
import 'package:dahsboard_admin_edulog/model/AttendanceModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AttendanceFilter {
  today,
  thisWeek,
  thisMonth,
  thisSemester,
}

class DashboardController extends GetxController {
  final supabase = Supabase.instance.client;

  final authC = Get.find<AuthController>();

  RxBool showAnnouncementWidget = true.obs;

  var isLoading = false.obs;

  RxString chartType = 'Line'.obs; // Options: 'Line', 'Bar', 'Pie'
  RxString timeFilter = 'Minggu Ini'.obs;
  RxInt totalSiswa = 0.obs;

  RxMap<String, int> attendanceStats = <String, int>{}.obs;

  RxList<AttendanceModel> attendanceData = <AttendanceModel>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // attendanceStats.value = {};
    _initSelf();
  }

  _initSelf() async {
    await getStudents();
    await getAttendance();
    await _calculateStats();
  }

  _calculateStats() async {
    final result =
        AttendanceHelper.processAttendance(attendanceData, totalSiswa.value);

    attendanceStats.assignAll(result);
  }

  DateTimeRange getDateRange(AttendanceFilter filter) {
    final now = DateTime.now();

    switch (filter) {
      case AttendanceFilter.today:
        final start = DateTime(now.year, now.month, now.day);
        return DateTimeRange(
          start: start,
          end: start.add(const Duration(days: 1)),
        );

      case AttendanceFilter.thisWeek:
        final startWeek = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday - 1));
        return DateTimeRange(
          start: startWeek,
          end: startWeek.add(const Duration(days: 7)),
        );

      case AttendanceFilter.thisMonth:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        return DateTimeRange(start: start, end: end);

      case AttendanceFilter.thisSemester:
        final isFirstSemester = now.month <= 6;
        final start = DateTime(
          now.year,
          isFirstSemester ? 1 : 7,
          1,
        );
        final end = DateTime(
          now.year,
          isFirstSemester ? 7 : 13,
          1,
        );
        return DateTimeRange(start: start, end: end);
    }
  }

  Future<void> getStudents() async {
    try {
      isLoading.value = true;

      final res = await supabase
          .from('students')
          .select(
            'id',
            const FetchOptions(
              count: CountOption.exact,
              head: true,
            ),
          );
          // .eq('school_id', authC.schoolId.value);

      final count = res.count ?? 0;

      totalSiswa.value = count;
    } catch (e, s) {
      totalSiswa.value = 0;
      print('getStudents error: $e');
      print(s);
    } finally {
      isLoading.value = false;
    }
  }

  getAttendance() async {
    try {
      isLoading(true);

      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await supabase
          .from('attendance_logs')
          .select('''status,check_in_time,check_out_time''')
          .eq('school_id', authC.schoolId.value)
          .gte('date_log', startOfDay.toIso8601String())
          .lt('date_log', endOfDay.toIso8601String());

      if (response != null) {
        for (var element in response) {
          attendanceData.add(AttendanceModel(
            cekIn: element['check_in_time'],
            cekOut: element['check_out_time'],
            status: element['status'].toLowerCase(),
          ));
        }
      }
    } catch (e) {
    } finally {
      isLoading(false);
    }
  }
}
