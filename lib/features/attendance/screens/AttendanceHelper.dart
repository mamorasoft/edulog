import 'package:dahsboard_admin_edulog/controller/DashboardController.dart';
import 'package:dahsboard_admin_edulog/model/AttendanceModel.dart';
import 'package:dahsboard_admin_edulog/model/ChartPoints.dart';

class AttendanceHelper {
  // Patokan Jam Masuk
  static const String jamMasukPatokan = "07:00:00";

  static Map<String, int> processAttendance(
      List<AttendanceModel> logs, int totalStudents) {
    int hadir = 0;
    int terlambat = 0;
    int izin = 0;
    int lengkap = 0;
    int tidakLengkap = 0;

    for (var log in logs) {
      String status = log.status ?? '';
      String? checkIn = log.cekIn;
      String? checkOut = log.cekOut;

      if (status == 'hadir') {
        hadir++;

        // Cek Terlambat
        if (checkIn != null) {
          // Ambil jam saja dari string checkIn (format biasanya HH:mm:ss atau ISO)
          if (isLate(checkIn, jamMasukPatokan)) {
            terlambat++;
          }
        }

        // Cek Kelengkapan
        if (checkIn != null && checkOut != null) {
          lengkap++;
        } else {
          tidakLengkap++;
        }
      } else if (status == 'izin') {
        izin++;
      }
    }

    int alpa = totalStudents - (hadir + izin);

    return {
      'hadir': hadir,
      'terlambat': terlambat,
      'izin': izin,
      'alpa': alpa < 0 ? 0 : alpa,
      'lengkap': lengkap,
      'tidakLengkap': tidakLengkap,
    };
  }

  static bool isLate(String checkInTime, String limitTime) {
    try {
      final checkIn = DateTime.parse(checkInTime);
      final limit = DateTime(
        checkIn.year,
        checkIn.month,
        checkIn.day,
        int.parse(limitTime.split(':')[0]),
        int.parse(limitTime.split(':')[1]),
      );

      return checkIn.isAfter(limit);
    } catch (_) {
      return false;
    }
  }

  static List<ChartPoints> build({
    required List<AttendanceModel> data,
    required AttendanceFilter filter,
  }) {
    switch (filter) {
      case AttendanceFilter.thisWeek:
        return _byDay(data);

      case AttendanceFilter.thisMonth:
        return _byWeek(data);

      case AttendanceFilter.thisSemester:
        return _byMonth(data);

      case AttendanceFilter.today:
        return _byHour(data); // optional
    }
  }

  static List<ChartPoints> _byDay(List<AttendanceModel> data) {
    final labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final Map<String, int> counter = {
      for (var l in labels) l: 0,
    };

    for (var e in data) {
      final date = DateTime.parse(e.cekIn!);
      final day = _dayLabel(date);

      if (counter.containsKey(day)) {
        counter[day] = counter[day]! + 1;
      }
    }

    return labels
        .map((l) => ChartPoints(label: l, value: counter[l]!))
        .toList();
  }

  static List<ChartPoints> _byWeek(List<AttendanceModel> data) {
    final Map<int, int> weekCounter = {};

    for (var e in data) {
      final date = DateTime.parse(e.cekIn!);
      final week = (((date.day - 1) / 7).floor() + 1).clamp(1, 5);

      weekCounter[week] = (weekCounter[week] ?? 0) + 1;
    }

    final maxWeek = weekCounter.keys.isEmpty
        ? 4
        : weekCounter.keys.reduce((a, b) => a > b ? a : b);

    return List.generate(maxWeek, (i) {
      final week = i + 1;
      return ChartPoints(
        label: 'Minggu $week',
        value: weekCounter[week] ?? 0,
      );
    });
  }

  static List<ChartPoints> _byMonth(List<AttendanceModel> data) {
    final Map<int, int> monthCounter = {};

    for (var e in data) {
      final date = DateTime.parse(e.cekIn!);
      final month = date.month;

      monthCounter[month] = (monthCounter[month] ?? 0) + 1;
    }

    final now = DateTime.now();
    final isFirstSemester = now.month <= 6;
    final startMonth = isFirstSemester ? 1 : 7;

    return List.generate(6, (i) {
      final month = startMonth + i;
      return ChartPoints(
        label: _monthLabel(month),
        value: monthCounter[month] ?? 0,
      );
    });
  }

  static List<ChartPoints> _byHour(List<AttendanceModel> data) {
    final Map<int, int> hourCounter = {};

    for (var e in data) {
      final date = DateTime.parse(e.cekIn!);
      final hour = date.hour;

      hourCounter[hour] = (hourCounter[hour] ?? 0) + 1;
    }

    return List.generate(24, (i) {
      return ChartPoints(
        label: '$i',
        value: hourCounter[i] ?? 0,
      );
    });
  }

  static String _dayLabel(DateTime d) {
    const map = {
      1: 'Sen',
      2: 'Sel',
      3: 'Rab',
      4: 'Kam',
      5: 'Jum',
      6: 'Sab',
      7: 'Min',
    };
    return map[d.weekday]!;
  }

  static String _monthLabel(int m) {
    const map = {
      1: 'Jan',
      2: 'Feb',
      3: 'Mar',
      4: 'Apr',
      5: 'Mei',
      6: 'Jun',
      7: 'Jul',
      8: 'Agu',
      9: 'Sep',
      10: 'Okt',
      11: 'Nov',
      12: 'Des',
    };
    return map[m]!;
  }
}
