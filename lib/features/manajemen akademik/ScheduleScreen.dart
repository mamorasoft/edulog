import 'dart:ui';

import 'package:dahsboard_admin_edulog/controller/manajemen%20akademik/ScheduleController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:dahsboard_admin_edulog/model/TeacherModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/AcademicModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/ScheduleModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SchedulesScreen extends StatelessWidget {
  SchedulesScreen({super.key});

  final scheduleC = Get.put(ScheduleController());

  // Warna Utama EduLog
  final Color primaryBlue = const Color(0xFF1565C0);
  final Color secondaryBlue = const Color(0xFF42A5F5);
  final Color accentLight = const Color(0xFFE3F2FD);

  final List<String> days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu'
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      // Tinggi responsif
      height: MediaQuery.of(context).size.height * 0.85,
      constraints: const BoxConstraints(minHeight: 600),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // Sedikit dikecilkan radiusnya
      ),
      child: Stack(
        children: [
          // --- BACKGROUND CORAK (EDUCATIONAL PATTERN) ---
          _buildEducationalBackground(),

          // --- MAIN CONTENT ---
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. HEADER & FILTER (Dibuat Lebih Kompak) ---
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: AppColors.slate200.withOpacity(0.5))),
                  ),
                  child: Obx(() {
                    if (scheduleC.isLoadingInitial.value) {
                      return Center(
                        child: CircularProgressIndicator(color: primaryBlue),
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildFilterDropdown(
                          "Tahun Ajaran",
                          Icons.calendar_today_rounded,
                          items: scheduleC.listAcademic,
                          value: scheduleC.selectedTahunAjaran.value!,
                          onChanged: (val) async {
                            scheduleC.selectedTahunAjaran.value = val;
                            scheduleC.fetchSchedules();
                          },
                        ),
                        const SizedBox(width: 16),
                        _buildFilterDropdown(
                          "Pilih Kelas",
                          Icons.meeting_room_rounded,
                          itemClass: scheduleC.classes,
                          valueClass: scheduleC.selectedClass.value,
                          onChangedClass: (val) async {
                            scheduleC.selectedClass.value = val;
                            scheduleC.fetchSchedules();
                          },
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () => _showScheduleFormModal(context),
                          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                          label: const Text("Tambah Jadwal",
                              style: TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 2,
                            shadowColor: primaryBlue.withOpacity(0.4),
                          ),
                        )
                      ],
                    );
                  }),
                ),

                const SizedBox(height: 16),

                // --- 2. BOARD MINGGUAN (HORIZONTAL SCROLL) ---
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 20, right: 4, bottom: 20),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: days.length,
                    itemBuilder: (context, index) {
                      return _buildDayColumn(days[index]);
                    },
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: EDUCATIONAL BACKGROUND ---
  Widget _buildEducationalBackground() {
    return Stack(
      children: [
        _buildPatternIcon(Icons.schedule_rounded, top: 40, left: 30, angle: -0.2, size: 70),
        _buildPatternIcon(Icons.book_rounded, top: 180, right: 60, angle: 0.3, size: 90),
        _buildPatternIcon(Icons.history_toggle_off_rounded, bottom: 120, left: 50, angle: 0.1, size: 80),
        _buildPatternIcon(Icons.event_note_rounded, bottom: 80, right: 80, angle: -0.4, size: 60),
        _buildPatternIcon(Icons.alarm_rounded, top: 320, left: -20, angle: 0.5, size: 100),
        _buildPatternIcon(Icons.assignment_rounded, top: 450, right: 20, angle: -0.2, size: 90),
      ],
    );
  }

  Widget _buildPatternIcon(IconData icon, {double? top, double? bottom, double? left, double? right, required double angle, required double size}) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: Transform.rotate(
        angle: angle,
        child: Icon(icon, size: size, color: primaryBlue.withOpacity(0.04)),
      ),
    );
  }

  // --- WIDGET: Kolom Per Hari (DIKECILKAN & HORIZONTAL) ---
  Widget _buildDayColumn(String day) {
    return Obx(() {
      List<ScheduleModel> schedulesToday =
          scheduleC.listSchedule.where((s) => s.day == day).toList();

      schedulesToday.sort((a, b) => a.startTime!.compareTo(b.startTime!));

      return Container(
        width: 290, // Lebar kolom dikecilkan agar muat banyak
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slate200.withOpacity(0.8)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 3))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Column(
              children: [
                // Header Hari (Dikecilkan)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: AppColors.slate200)),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 16, color: primaryBlue),
                        const SizedBox(width: 8),
                        Text(day,
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue)),
                      ],
                    ),
                  ),
                ),

                // List Jadwal Dinamis
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ...schedulesToday.map((schedule) {
                        return _buildScheduleCard(data: schedule);
                      }),

                      const SizedBox(height: 12),

                      // Tombol Tambah Spesifik Hari (Dikecilkan)
                      InkWell(
                        onTap: () {
                          _showScheduleFormModal(Get.context!, defaultDay: day);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.slate300,
                                style: BorderStyle.solid, width: 1.2),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.6),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_circle_outline,
                                  size: 18, color: AppColors.slate500),
                              const SizedBox(width: 6),
                              Text("Tambah Jadwal",
                                  style: const TextStyle(
                                      color: AppColors.slate600,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      );
    });
  }

  // --- WIDGET: Kartu Jadwal (LEBIH KOMPAK) ---
  Widget _buildScheduleCard({
    required ScheduleModel data,
  }) {
    final int colorIndex = (data.subjectId ?? 0) % 5;
    final List<Color> accentColors = [
      const Color(0xFF4facfe),
      const Color(0xFFff0844),
      const Color(0xFF43e97b),
      const Color(0xFFfa709a),
      const Color(0xFF667eea),
    ];
    final Color cardAccent = accentColors[colorIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 12), // Margin lebih kecil
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12), // Radius dikecilkan
        border: Border.all(color: AppColors.slate200, width: 1.2),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate200.withOpacity(0.5),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: cardAccent), // Pita warna dipertipis
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12), // Padding dikurangi dari 16 ke 12
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: Text(data.subject ?? "Pelajaran",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14, // Font dikecilkan
                                      color: AppColors.slate800))),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.slate50,
                              shape: BoxShape.circle,
                            ),
                            child: PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.more_vert_rounded,
                                  size: 18, color: AppColors.slate500),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              onSelected: (val) {
                                if (val == 'edit') {
                                  _showScheduleFormModal(Get.context!,
                                      existingData: data);
                                } else if (val == 'delete') {
                                  ScaffoldMessenger.of(Get.context!).showSnackBar(
                                      const SnackBar(
                                          content: Text("Jadwal berhasil dihapus!"),
                                          backgroundColor: Colors.red));
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                    value: 'edit',
                                    child: Row(children: [
                                      Icon(Icons.edit_rounded, size: 16, color: primaryBlue),
                                      const SizedBox(width: 8),
                                      const Text("Edit", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))
                                    ])),
                                const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(children: [
                                      Icon(Icons.delete_rounded, size: 16, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text("Hapus", style: TextStyle(fontSize: 13, color: Colors.red, fontWeight: FontWeight.w600))
                                    ])),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.person_rounded, size: 14, color: cardAccent),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(data.teacher ?? "Guru",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.slate700, fontWeight: FontWeight.w600))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 14, color: AppColors.slate500),
                          const SizedBox(width: 6),
                          Text("${data.startTime} - ${data.endTime}",
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slate700,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- SMART MODAL DENGAN LOGIKA SIMPAN & EDIT (Dibuat lebih kompak ukurannya) ---
  void _showScheduleFormModal(BuildContext context,
      {String? defaultDay, ScheduleModel? existingData}) {
    TextEditingController timeStartCtrl =
        TextEditingController(text: existingData?.startTime ?? "");
    TextEditingController timeEndCtrl =
        TextEditingController(text: existingData?.endTime ?? "");
    bool isEdit = existingData != null;
    
    if (isEdit) {
      scheduleC.selectedDay.value = existingData.day!;
      scheduleC.selectedSubject.value = scheduleC.listSubject
          .firstWhereOrNull((e) => e.id == existingData.subjectId);
      scheduleC.selectedTeacher.value = scheduleC.listTeacher
          .firstWhereOrNull((e) => e.id == existingData.teacherId);
    } else {
      scheduleC.selectedDay.value = defaultDay ?? days.first;
      scheduleC.selectedSubject.value = null;
      scheduleC.selectedTeacher.value = null;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: 420, // Modal sedikit dikecilkan lebarnya
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, spreadRadius: -5)
              ]
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: isEdit ? Colors.orange.withOpacity(0.1) : accentLight,
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(
                            isEdit ? Icons.edit_calendar_rounded : Icons.add_alarm_rounded,
                            color: isEdit ? Colors.orange : primaryBlue, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(isEdit ? "Edit Jadwal" : "Jadwal Baru",
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: AppColors.slate800,
                                letterSpacing: -0.5)),
                      ),
                      Container(
                        decoration: BoxDecoration(color: AppColors.slate50, shape: BoxShape.circle),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: AppColors.slate500, size: 20),
                        ),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: AppColors.slate50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.slate200, width: 1.5)),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, size: 18, color: AppColors.slate500),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                    "Jadwal Kelas: ${scheduleC.selectedClass.value?.name ?? '-'} "
                                    "(${scheduleC.selectedTahunAjaran.value?.nama ?? '-'})",
                                    style: const TextStyle(color: AppColors.slate700, fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFormLabel("Hari Pelajaran"),
                        _buildDropdownWrapper(
                          DropdownButton(
                              isExpanded: true, underline: const SizedBox(),
                              value: scheduleC.selectedDay.value,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.slate400),
                              style: const TextStyle(color: AppColors.slate800, fontWeight: FontWeight.w600, fontSize: 14),
                              items: days.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (dynamic val) => scheduleC.selectedDay.value = val),
                        ),
                        const SizedBox(height: 16),
                        _buildFormLabel("Mata Pelajaran"),
                        _buildDropdownWrapper(
                          DropdownButton<SubjectModel>(
                              isExpanded: true, underline: const SizedBox(),
                              value: scheduleC.selectedSubject.value,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.slate400),
                              style: const TextStyle(color: AppColors.slate800, fontWeight: FontWeight.w600, fontSize: 14),
                              items: scheduleC.listSubject.map((e) => DropdownMenuItem<SubjectModel>(value: e, child: Text(e.subject!))).toList(),
                              onChanged: (dynamic val) => scheduleC.selectedSubject.value = val),
                        ),
                        const SizedBox(height: 16),
                        _buildFormLabel("Guru Pengajar"),
                        _buildDropdownWrapper(
                          DropdownButton<TeacherModel>(
                              isExpanded: true, underline: const SizedBox(),
                              value: scheduleC.selectedTeacher.value,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.slate400),
                              style: const TextStyle(color: AppColors.slate800, fontWeight: FontWeight.w600, fontSize: 14),
                              items: scheduleC.listTeacher.map((e) => DropdownMenuItem<TeacherModel>(value: e, child: Text(e.name!))).toList(),
                              onChanged: (dynamic val) => scheduleC.selectedTeacher.value = val),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFormLabel("Jam Mulai"),
                                  _buildTimePickerField(context, timeStartCtrl, setModalState),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFormLabel("Jam Selesai"),
                                  _buildTimePickerField(context, timeEndCtrl, setModalState),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: AppColors.slate300, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Batal",
                              style: TextStyle(color: AppColors.slate600, fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (timeStartCtrl.text.isEmpty || timeEndCtrl.text.isEmpty) {
                              Get.snackbar("Error", "Harap isi semua kolom!",
                                  backgroundColor: Colors.orangeAccent, colorText: Colors.white, margin: const EdgeInsets.all(16), borderRadius: 12);
                              return;
                            }

                            if (isEdit) {
                              scheduleC.updateSchedule(id: existingData.id!, startTime: timeStartCtrl.text, endTime: timeEndCtrl.text);
                              Get.snackbar("Sukses", "Jadwal berhasil diperbarui!",
                                  backgroundColor: Colors.green, colorText: Colors.white, margin: const EdgeInsets.all(16), borderRadius: 12);
                            } else {
                              scheduleC.addSchedule(startTime: timeStartCtrl.text, endTime: timeEndCtrl.text);
                              Get.snackbar("Sukses", "Jadwal baru berhasil ditambahkan!",
                                  backgroundColor: primaryBlue, colorText: Colors.white, margin: const EdgeInsets.all(16), borderRadius: 12);
                            }

                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.save_rounded, color: Colors.white, size: 18),
                          label: Text(isEdit ? "Simpan" : "Simpan",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                            shadowColor: primaryBlue.withOpacity(0.4),
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      }),
    );
  }

  // --- HELPER WIDGETS ---
  Widget _buildFormLabel(String label) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 2),
        child: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.slate700)));
  }
  
  // Wrapper untuk dropdown agar konsisten
  Widget _buildDropdownWrapper(Widget child) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
          border: Border.all(color: AppColors.slate200, width: 1.5),
          borderRadius: BorderRadius.circular(10),
          color: Colors.white),
      child: child,
    );
  }

  Widget _buildTimePickerField(BuildContext context, TextEditingController controller, StateSetter setModalState) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        readOnly: true,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        onTap: () async {
          TimeOfDay? pickedTime = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                  child: child!));
          if (pickedTime != null) {
            setModalState(() => controller.text =
                "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}");
          }
        },
        decoration: InputDecoration(
          hintText: "-- : --",
          hintStyle: const TextStyle(color: AppColors.slate400, fontWeight: FontWeight.w500),
          filled: true,
          fillColor: Colors.white,
          suffixIcon: const Icon(Icons.access_time_rounded, color: AppColors.slate400, size: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slate200, width: 1.5)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slate200, width: 1.5)),
          focusedBorder: BorderSide(color: primaryBlue, width: 2) == const BorderSide(color: Colors.transparent) ? const OutlineInputBorder() : OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: primaryBlue, width: 2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    IconData icon, {
    RxList<AcademicModel>? items,
    RxList<ClassesModel>? itemClass,
    AcademicModel? value,
    ClassesModel? valueClass,
    Function(AcademicModel?)? onChanged,
    Function(ClassesModel?)? onChangedClass,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.slate600)),
        const SizedBox(height: 6),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.slate200, width: 1.5)),
          child: DropdownButtonHideUnderline(
              child: label == "Tahun Ajaran"
                  ? DropdownButton<AcademicModel>(
                      value: value,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.slate400, size: 20),
                      style: const TextStyle(fontSize: 13, color: AppColors.slate800, fontWeight: FontWeight.w700),
                      onChanged: onChanged,
                      items: items!.map((val) => DropdownMenuItem(value: val, child: Text(val.nama!))).toList())
                  : DropdownButton<ClassesModel>(
                      value: valueClass,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.slate400, size: 20),
                      style: const TextStyle(fontSize: 13, color: AppColors.slate800, fontWeight: FontWeight.w700),
                      onChanged: onChangedClass,
                      items: itemClass!.map((val) => DropdownMenuItem(value: val, child: Text(val.name!))).toList())),
        ),
      ],
    );
  }
}