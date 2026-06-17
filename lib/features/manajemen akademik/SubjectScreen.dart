import 'package:dahsboard_admin_edulog/controller/manajemen%20akademik/SubjectController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubjectsScreen extends StatelessWidget {
  SubjectsScreen({super.key});

  final subjectC = Get.put(SubjectController());

  // Warna Utama EduLog (disamakan dengan screen sebelumnya)
  final Color primaryBlue = const Color(0xFF1565C0);
  final Color secondaryBlue = const Color(0xFF42A5F5);
  final Color accentLight = const Color(0xFFE3F2FD);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      constraints: const BoxConstraints(minHeight: 600),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white, // Warna dasar putih
        borderRadius: BorderRadius.circular(24),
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
                // --- 1. TOP ACTION BAR & SEARCH (Header Premium) ---
                Container(
                  padding: const EdgeInsets.only(bottom: 24, left: 16, right: 16, top: 16),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.slate200.withOpacity(0.5))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: primaryBlue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
                          ]
                        ),
                        child: Icon(Icons.menu_book_rounded, color: primaryBlue, size: 28),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Master Mata Pelajaran",
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.slate800,
                                    letterSpacing: -0.5)),
                            SizedBox(height: 4),
                            Text("Kelola daftar mata pelajaran yang akan digunakan pada jadwal kelas.",
                                style: TextStyle(fontSize: 14, color: AppColors.slate500)),
                          ],
                        ),
                      ),

                      // Smart Search Bar (Premium Look)
                      Obx(() {
                        return Container(
                          width: 280,
                          height: 48,
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                              color: AppColors.slate50,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.slate200, width: 1.5)),
                          child: TextField(
                            controller: subjectC.search.value,
                            onChanged: (val) {
                              subjectC.filterSearch(val);
                            },
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.slate700),
                            decoration: const InputDecoration(
                              hintText: "Cari pelajaran...",
                              hintStyle: TextStyle(color: AppColors.slate400, fontSize: 14, fontWeight: FontWeight.w500),
                              prefixIcon: Icon(Icons.search_rounded, color: AppColors.slate400, size: 22),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        );
                      }),

                      // Tombol Tambah Data
                      ElevatedButton.icon(
                        onPressed: () => subjectC.showFormModal(context),
                        icon: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
                        label: const Text("Tambah Data",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 4,
                          shadowColor: primaryBlue.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- 2. LIST CARD SECTION (GRID VIEW) ---
                Expanded(
                  child: Obx(() {
                    if (subjectC.isLoading.value) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: primaryBlue, strokeWidth: 3,
                        ),
                      );
                    }
                    
                    if (subjectC.filteredSubjects.isEmpty) {
                      return _buildEmptyState();
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 40, left: 16, right: 16),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 380, // Lebar ideal biar responsif
                        mainAxisExtent: 100, // Tinggi card disesuaikan agar lega
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemCount: subjectC.filteredSubjects.length,
                      itemBuilder: (context, index) {
                        return _buildSubjectCard(subjectC.filteredSubjects[index]);
                      },
                    );
                  }),
                ),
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
        _buildPatternIcon(Icons.import_contacts_rounded, top: 40, left: 30, angle: -0.2, size: 80),
        _buildPatternIcon(Icons.calculate_outlined, top: 180, right: 60, angle: 0.3, size: 100),
        _buildPatternIcon(Icons.science_outlined, bottom: 120, left: 50, angle: 0.1, size: 90),
        _buildPatternIcon(Icons.history_edu_rounded, bottom: 80, right: 80, angle: -0.4, size: 70),
        _buildPatternIcon(Icons.language_rounded, top: 320, left: -20, angle: 0.5, size: 120),
        _buildPatternIcon(Icons.biotech_rounded, top: 450, right: 20, angle: -0.2, size: 110),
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

  // --- WIDGET: CARD MATA PELAJARAN (PREMIUM) ---
  Widget _buildSubjectCard(SubjectModel data) {
    // Generate warna deterministik berdasarkan ID
    int colorIndex = (data.id ?? 0) % subjectC.avatarColors.length;
    String initial = data.subject != null && data.subject!.isNotEmpty 
        ? data.subject!.substring(0, 1).toUpperCase() 
        : "?";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slate200, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate300.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: -2,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          // Avatar Initial (Premium Badge)
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
                color: subjectC.avatarColors[colorIndex],
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: subjectC.avatarColors[colorIndex].withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))
                ]
            ),
            child: Center(
              child: Text(initial,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: subjectC.textColors[colorIndex])),
            ),
          ),
          const SizedBox(width: 16),
          
          // Nama Matkul
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.subject ?? "Tanpa Nama",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.slate800,
                      height: 1.2),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(6)
                  ),
                  child: Text("ID: SUBJ-${data.id?.toString().padLeft(4, '0') ?? '0000'}",
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate500)),
                ),
              ],
            ),
          ),
          
          // Opsi Edit/Delete
          Container(
            decoration: BoxDecoration(
              color: AppColors.slate50,
              shape: BoxShape.circle,
            ),
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.slate500, size: 22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tooltip: "Opsi Mata Pelajaran",
              onSelected: (val) {
                if (val == 'edit') {
                  subjectC.showFormModal(Get.context!, existingData: data);
                }
                if (val == 'delete') {
                  subjectC.showDeleteConfirmModal(data.id!, data.subject!);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_rounded, size: 18, color: primaryBlue),
                      const SizedBox(width: 12),
                      const Text("Edit Nama", style: TextStyle(fontWeight: FontWeight.w600))
                    ])),
                const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_rounded, size: 18, color: Colors.red),
                      SizedBox(width: 12),
                      Text("Hapus Data", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600))
                    ])),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- WIDGET: EMPTY STATE (Jika Pencarian Tidak Ketemu) ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: AppColors.slate200.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))
              ]
            ),
            child: const Icon(Icons.search_off_rounded, size: 80, color: AppColors.slate300),
          ),
          const SizedBox(height: 24),
          const Text("Mata Pelajaran Tidak Ditemukan", 
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.slate800, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          const Text("Coba gunakan kata kunci pencarian yang lain atau tambah data baru.",
              style: TextStyle(color: AppColors.slate500, fontSize: 15)),
        ],
      )
    );
  }
}