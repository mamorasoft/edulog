import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';

class TeachingJournalScreen extends StatefulWidget {
  const TeachingJournalScreen({super.key});

  @override
  State<TeachingJournalScreen> createState() => _TeachingJournalScreenState();
}

class _TeachingJournalScreenState extends State<TeachingJournalScreen> {
  // --- STATE FILTER ---
  String selectedTahunAjaran = '2025/2026 Genap';
  String selectedTeacher = 'Semua Guru';
  
  // STATE BARU: DateRange (Default: 7 Hari Terakhir)
  DateTimeRange selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );

  // --- DUMMY DATA JURNAL ---
  List<Map<String, dynamic>> dummyJournals = [
    {
      'id': 501, 'time': '07:00 - 08:30', 'class': 'VII A',
      'subject': 'Matematika', 'teacher': 'Bpk. Muhammad Wafi',
      'materi': 'Aljabar dan Persamaan Linear Satu Variabel. Latihan soal halaman 45.',
      'attendance_rate': '95%', 'status': 'Selesai',
    },
    {
      'id': 502, 'time': '08:30 - 10:00', 'class': 'VIII B',
      'subject': 'Bahasa Indonesia', 'teacher': 'Ibu Siti Aminah',
      'materi': 'Menulis Teks Laporan Hasil Observasi (Praktek Luar Kelas)',
      'attendance_rate': '100%', 'status': 'Selesai',
    },
  ];

  // Helper Array Bulan
  final List<String> monthNames = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];

  // --- FUNGSI PILIH RENTANG TANGGAL (BARU) ---
  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1565C0), // Warna utama seleksi
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        // TODO: Panggil GetX Controller untuk fetch data sesuai range tanggal baru
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Format Text Date Range (Contoh: "14 Feb - 21 Feb 2026")
    String formattedStartDate = "${selectedDateRange.start.day} ${monthNames[selectedDateRange.start.month - 1]}";
    String formattedEndDate = "${selectedDateRange.end.day} ${monthNames[selectedDateRange.end.month - 1]} ${selectedDateRange.end.year}";
    String displayDateRange = "$formattedStartDate  -  $formattedEndDate";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- 1. HEADER & GLOBAL STATS ---
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.assignment_ind_rounded, color: Color(0xFF1565C0), size: 28),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Jurnal Mengajar Guru", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.slate800)),
                  SizedBox(height: 4),
                  Text("Pantau aktivitas belajar mengajar dan koreksi presensi siswa.", style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // --- 2. FILTER BAR (Tahun Ajaran, RENTANG TANGGAL, Guru) ---
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              _buildFilterDropdown("Tahun Ajaran", Icons.calendar_today, selectedTahunAjaran, ['2025/2026 Ganjil', '2025/2026 Genap'], (val) => setState(() => selectedTahunAjaran = val!)),
              const SizedBox(width: 20),
              
              // DATE RANGE PICKER BUTTON (BARU)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Rentang Tanggal", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate500)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDateRange(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.slate200)),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range_rounded, size: 16, color: AppColors.slate600),
                          const SizedBox(width: 12),
                          Text(displayDateRange, style: const TextStyle(fontSize: 13, color: AppColors.slate800, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_drop_down_rounded, size: 18, color: AppColors.slate500),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              
              _buildFilterDropdown("Filter Guru", Icons.person, selectedTeacher, ['Semua Guru', 'Bpk. Muhammad Wafi', 'Ibu Siti Aminah'], (val) => setState(() => selectedTeacher = val!)),
              const Spacer(),
              
              // Tombol Terapkan Filter (Atau Export)
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.print_rounded, size: 18, color: AppColors.slate600),
                label: const Text("Cetak Laporan", style: TextStyle(color: AppColors.slate700, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  side: const BorderSide(color: AppColors.slate300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              )
            ],
          ),
        ),

        const SizedBox(height: 24),

        // --- 3. JURNAL TABLE SECTION ---
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TABLE HEADER
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: const BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  border: Border(bottom: BorderSide(color: AppColors.slate200)),
                ),
                child: const Row(
                  children: [
                    Expanded(flex: 2, child: Text("Waktu & Kelas", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate600))),
                    Expanded(flex: 3, child: Text("Guru & Mata Pelajaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate600))),
                    Expanded(flex: 4, child: Text("Materi / Jurnal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate600))),
                    Expanded(flex: 2, child: Text("Presensi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate600))),
                    Expanded(flex: 1, child: Text("Aksi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate600), textAlign: TextAlign.center)),
                  ],
                ),
              ),
              
              // TABLE BODY
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dummyJournals.length,
                separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.slate100),
                itemBuilder: (context, index) => _buildJournalRow(dummyJournals[index]),
              ),
            ],
          ),
        ),
      ],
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
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.slate500),
              style: const TextStyle(fontSize: 14, color: AppColors.slate800, fontWeight: FontWeight.w600),
              onChanged: onChanged,
              items: items.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJournalRow(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['time'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.slate800)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(4)),
                  child: Text("Kelas ${data['class']}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.slate600)),
                )
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['teacher'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.slate800)),
                const SizedBox(height: 2),
                Text(data['subject'], style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(data['materi'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.slate600, height: 1.4)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
                  child: const Icon(Icons.people_alt_rounded, size: 16, color: Colors.blue),
                ),
                const SizedBox(width: 8),
                Text(data['attendance_rate'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.slate800, fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () => _showDetailKoreksi(context, data),
                icon: const Icon(Icons.remove_red_eye_rounded, size: 16, color: Colors.white),
                label: const Text("Detail", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =======================================================
  // MODAL PREMIUM: DETAIL SISWA & KOREKSI
  // =======================================================
  void _showDetailKoreksi(BuildContext context, Map<String, dynamic> journal) {
    List<Map<String, dynamic>> modalStudents = [
      {'nis': '2025001', 'name': 'Ahmad Dani', 'status': 'HADIR'},
      {'nis': '2025002', 'name': 'Budi Santoso', 'status': 'ALPHA'},
      {'nis': '2025003', 'name': 'Citra Lestari', 'status': 'HADIR'},
      {'nis': '2025004', 'name': 'Dina Maria', 'status': 'IZIN'},
      {'nis': '2025005', 'name': 'Eko Saputra', 'status': 'HADIR'},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.zero,
            content: SizedBox(
              width: 700, 
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      border: const Border(bottom: BorderSide(color: AppColors.slate200))
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Detail Jurnal & Presensi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.slate800)),
                            IconButton(
                              onPressed: () => Navigator.pop(context), 
                              icon: const Icon(Icons.close_rounded, color: AppColors.slate500),
                              constraints: const BoxConstraints(), padding: EdgeInsets.zero,
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _infoRow(Icons.meeting_room_rounded, "Kelas", journal['class']),
                                  const SizedBox(height: 8),
                                  _infoRow(Icons.menu_book_rounded, "Mata Pelajaran", journal['subject']),
                                  const SizedBox(height: 8),
                                  _infoRow(Icons.access_time_rounded, "Waktu Sesi", journal['time']),
                                ],
                              )
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _infoRow(Icons.person_outline_rounded, "Guru Pengajar", journal['teacher']),
                                  const SizedBox(height: 8),
                                  const Text("Materi / Catatan Jurnal:", style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.slate200), borderRadius: BorderRadius.circular(8)),
                                    child: Text(journal['materi'], style: const TextStyle(fontSize: 12, color: AppColors.slate700, fontStyle: FontStyle.italic)),
                                  )
                                ],
                              )
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Daftar Hadir Siswa", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.slate800)),
                            Container(
                              width: 200, height: 35,
                              decoration: BoxDecoration(border: Border.all(color: AppColors.slate300), borderRadius: BorderRadius.circular(8)),
                              child: const TextField(
                                decoration: InputDecoration(hintText: "Cari siswa...", border: InputBorder.none, prefixIcon: Icon(Icons.search, size: 16), contentPadding: EdgeInsets.symmetric(vertical: 10)),
                                style: TextStyle(fontSize: 12),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 300, 
                          decoration: BoxDecoration(border: Border.all(color: AppColors.slate200), borderRadius: BorderRadius.circular(12)),
                          child: ListView.separated(
                            itemCount: modalStudents.length,
                            separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.slate100),
                            itemBuilder: (context, index) {
                              var student = modalStudents[index];
                              return _buildStudentCorrectionRow(student, (newStatus) {
                                setModalState(() {
                                  student['status'] = newStatus;
                                });
                              });
                            }
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.all(24).copyWith(top: 0),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup", style: TextStyle(color: AppColors.slate500, fontWeight: FontWeight.bold))),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Koreksi presensi berhasil disimpan!"), backgroundColor: Colors.green));
                }, 
                icon: const Icon(Icons.save_rounded, size: 18, color: Colors.white), 
                label: const Text("Simpan Koreksi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              )
            ],
          );
        }
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.slate400),
        const SizedBox(width: 8),
        Text("$label: ", style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate800), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildStudentCorrectionRow(Map<String, dynamic> student, Function(String) onStatusChanged) {
    String status = student['status'];
    Color statusColor = status == 'HADIR' ? Colors.green : (status == 'ALPHA' ? Colors.red : (status == 'IZIN' ? Colors.orange : Colors.blue));
    IconData statusIcon = status == 'HADIR' ? Icons.check_circle_rounded : (status == 'ALPHA' ? Icons.cancel_rounded : Icons.info_rounded);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.slate100,
            child: Text(student['name'].substring(0, 1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate600)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.slate800)),
                Text("NIS: ${student['nis']}", style: const TextStyle(fontSize: 11, color: AppColors.slate500)),
              ],
            ),
          ),
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withOpacity(0.5)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: status,
                icon: Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: statusColor),
                alignment: Alignment.center,
                items: ['HADIR', 'SAKIT', 'IZIN', 'ALPHA'].map((s) {
                  return DropdownMenuItem(
                    value: s, 
                    child: Row(
                      children: [
                        if (s == status) Icon(statusIcon, size: 14, color: statusColor) else const SizedBox(width: 14),
                        const SizedBox(width: 6),
                        Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: s == status ? statusColor : AppColors.slate700)),
                      ],
                    )
                  );
                }).toList(),
                onChanged: (val) => onStatusChanged(val!),
              ),
            ),
          )
        ],
      ),
    );
  }
}