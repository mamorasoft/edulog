import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';

class AttendanceRecapScreen extends StatefulWidget {
  const AttendanceRecapScreen({super.key});

  @override
  State<AttendanceRecapScreen> createState() => _AttendanceRecapScreenState();
}

class _AttendanceRecapScreenState extends State<AttendanceRecapScreen> {
  // --- STATE FILTER ---
  String _selectedYear = "2025/2026 Genap";
  String _selectedClass = "Semua Kelas";
  String _selectedTeacher = "Semua Guru";
  String _searchQuery = "";
  
  // Default Range: 7 Hari Terakhir
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );

  final List<String> monthNames = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];

  // --- MOCK DATA ABSENSI PER MATKUL (Sistem Baru v1.1.0) ---
  final List<Map<String, dynamic>> _attendanceData = [
    {
      "date": "21 Feb 2026",
      "name": "Ahmad Fauzi",
      "kelas": "VII A",
      "subject": "Matematika",
      "teacher": "Bpk. Muhammad Wafi",
      "time": "07:00 - 08:30",
      "status": "Hadir",
    },
    {
      "date": "21 Feb 2026",
      "name": "Bunga Citra",
      "kelas": "VII A",
      "subject": "Matematika",
      "teacher": "Bpk. Muhammad Wafi",
      "time": "07:00 - 08:30",
      "status": "Hadir",
    },
    {
      "date": "21 Feb 2026",
      "name": "Citra Kirana",
      "kelas": "VII A",
      "subject": "Matematika",
      "teacher": "Bpk. Muhammad Wafi",
      "time": "07:00 - 08:30",
      "status": "Sakit",
    },
    {
      "date": "21 Feb 2026",
      "name": "Dimas Anggara",
      "kelas": "VII A",
      "subject": "Matematika",
      "teacher": "Bpk. Muhammad Wafi",
      "time": "07:00 - 08:30",
      "status": "Alpha",
    },
    {
      "date": "21 Feb 2026",
      "name": "Ahmad Fauzi",
      "kelas": "VII A",
      "subject": "Bahasa Indonesia",
      "teacher": "Ibu Siti Aminah",
      "time": "08:30 - 10:00",
      "status": "Hadir",
    },
    {
      "date": "21 Feb 2026",
      "name": "Dimas Anggara",
      "kelas": "VII A",
      "subject": "Bahasa Indonesia",
      "teacher": "Ibu Siti Aminah",
      "time": "08:30 - 10:00",
      "status": "Izin", // Tadi matkul MTK Alpha, sekarang B.Indo Izin (Bolos terpantau!)
    },
  ];

  @override
  Widget build(BuildContext context) {
    // --- LOGIC FILTER ---
    List<Map<String, dynamic>> filteredData = _attendanceData.where((data) {
      bool matchClass = _selectedClass == "Semua Kelas" || data['kelas'] == _selectedClass;
      bool matchTeacher = _selectedTeacher == "Semua Guru" || data['teacher'] == _selectedTeacher;
      bool matchName = data['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      // Catatan: matchDateRange nanti di-handle di GetX Controller menggunakan query Supabase
      return matchClass && matchTeacher && matchName;
    }).toList();

    String formattedStartDate = "${_selectedDateRange.start.day} ${monthNames[_selectedDateRange.start.month - 1]}";
    String formattedEndDate = "${_selectedDateRange.end.day} ${monthNames[_selectedDateRange.end.month - 1]} ${_selectedDateRange.end.year}";

    return Container(
      height: MediaQuery.of(context).size.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HEADER ---
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.bar_chart_rounded, color: Color(0xFF1565C0), size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Laporan Absensi Akademik", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.slate800)),
                    SizedBox(height: 4),
                    Text("Pantau rekap kehadiran siswa per mata pelajaran secara mendetail.", style: TextStyle(fontSize: 14, color: AppColors.slate500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- FILTER SECTION (DIBUAT 2 BARIS BIAR RAPI) ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate200),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              children: [
                // BARIS 1: Dropdown & Date Picker
                Row(
                  children: [
                    Expanded(child: _buildFilterDropdown("Tahun Ajaran", Icons.calendar_today, _selectedYear, ['2025/2026 Ganjil', '2025/2026 Genap'], (val) => setState(() => _selectedYear = val!))),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Rentang Tanggal", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate500)),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: context, initialDateRange: _selectedDateRange, firstDate: DateTime(2020), lastDate: DateTime(2030),
                                builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF1565C0))), child: child!),
                              );
                              if (picked != null) setState(() => _selectedDateRange = picked);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 40, padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.slate200)),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range_rounded, size: 16, color: AppColors.slate600),
                                  const SizedBox(width: 12),
                                  Text("$formattedStartDate  -  $formattedEndDate", style: const TextStyle(fontSize: 13, color: AppColors.slate800, fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  const Icon(Icons.arrow_drop_down_rounded, size: 18, color: AppColors.slate500),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _buildFilterDropdown("Kelas", Icons.meeting_room_rounded, _selectedClass, ["Semua Kelas", "VII A", "VII B", "VIII A"], (val) => setState(() => _selectedClass = val!))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildFilterDropdown("Guru Pengajar", Icons.person, _selectedTeacher, ["Semua Guru", "Bpk. Muhammad Wafi", "Ibu Siti Aminah"], (val) => setState(() => _selectedTeacher = val!))),
                  ],
                ),
                
                const SizedBox(height: 16),
                const Divider(color: AppColors.slate100),
                const SizedBox(height: 16),

                // BARIS 2: Search & Action Buttons
                Row(
                  children: [
                    // Search Bar Siswa
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.slate200)),
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          decoration: const InputDecoration(
                            hintText: "Cari berdasarkan nama siswa...",
                            hintStyle: TextStyle(fontSize: 13, color: AppColors.slate400),
                            prefixIcon: Icon(Icons.search, color: AppColors.slate400, size: 20),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 1),
                    // Export Button
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Laporan Absensi (Excel) sedang disiapkan..."), backgroundColor: Color(0xFF1565C0)));
                      },
                      icon: const Icon(Icons.file_download_outlined, size: 20, color: Colors.white),
                      label: const Text("Export Laporan (Excel)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0), // primaryBlue
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- STATS SUMMARY ---
          Row(
            children: [
              _buildSummaryCard("Total Hadir", filteredData.where((e) => e['status'] == 'Hadir').length.toString(), Colors.green.shade600, Colors.green.shade50),
              const SizedBox(width: 16),
              _buildSummaryCard("Total Izin", filteredData.where((e) => e['status'] == 'Izin').length.toString(), Colors.orange.shade600, Colors.orange.shade50),
              const SizedBox(width: 16),
              _buildSummaryCard("Total Sakit", filteredData.where((e) => e['status'] == 'Sakit').length.toString(), Colors.blue.shade600, Colors.blue.shade50),
              const SizedBox(width: 16),
              _buildSummaryCard("Total Alpha", filteredData.where((e) => e['status'] == 'Alpha').length.toString(), Colors.red.shade600, Colors.red.shade50),
            ],
          ),
          const SizedBox(height: 24),

          // --- DATA TABLE ---
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.slate200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: const BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(bottom: BorderSide(color: AppColors.slate200)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(flex: 2, child: Text("TANGGAL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 3, child: Text("SISWA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 1, child: Text("KELAS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 3, child: Text("MATA PELAJARAN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 3, child: Text("GURU", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 2, child: Text("WAKTU", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                        Expanded(flex: 2, child: Text("STATUS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.slate500))),
                      ],
                    ),
                  ),

                  // Table Body
                  Expanded(
                    child: filteredData.isEmpty
                        ? const Center(child: Text("Data tidak ditemukan", style: TextStyle(color: AppColors.slate400)))
                        : ListView.separated(
                            itemCount: filteredData.length,
                            separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.slate100),
                            itemBuilder: (context, index) {
                              final item = filteredData[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                child: Row(
                                  children: [
                                    Expanded(flex: 2, child: Text(item['date'], style: const TextStyle(fontSize: 12, color: AppColors.slate600))),
                                    Expanded(flex: 3, child: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate800))),
                                    Expanded(flex: 1, child: Text(item['kelas'], style: const TextStyle(fontSize: 12, color: AppColors.slate600))),
                                    Expanded(flex: 3, child: Text(item['subject'], style: const TextStyle(fontSize: 12, color: AppColors.slate700))),
                                    Expanded(flex: 3, child: Text(item['teacher'], style: const TextStyle(fontSize: 12, color: AppColors.slate600))),
                                    Expanded(flex: 2, child: Text(item['time'], style: const TextStyle(fontSize: 12, color: AppColors.slate600))),
                                    Expanded(flex: 2, child: _buildStatusBadge(item['status'])),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildFilterDropdown(String label, IconData icon, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate500)),
        const SizedBox(height: 8),
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.slate200)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.slate500),
              style: const TextStyle(fontSize: 13, color: AppColors.slate800, fontWeight: FontWeight.w600),
              onChanged: onChanged,
              items: items.map((val) => DropdownMenuItem(value: val, child: Text(val, overflow: TextOverflow.ellipsis))).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String label, String count, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.slate200)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.analytics_rounded, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.slate800)),
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate500)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = AppColors.slate500;
    Color bg = AppColors.slate100;

    switch (status) {
      case 'Hadir':
        color = Colors.green.shade700; bg = Colors.green.shade50;
        break;
      case 'Sakit':
        color = Colors.blue.shade700; bg = Colors.blue.shade50;
        break;
      case 'Izin':
        color = Colors.orange.shade700; bg = Colors.orange.shade50;
        break;
      case 'Alpha':
        color = Colors.red.shade700; bg = Colors.red.shade50;
        break;
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.2))),
        child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }
}