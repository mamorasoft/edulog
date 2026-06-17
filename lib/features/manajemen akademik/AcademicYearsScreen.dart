import 'package:dahsboard_admin_edulog/controller/manajemen%20akademik/AcademicYearController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/AcademicModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AcademicYearScreen extends StatelessWidget {
  AcademicYearScreen({super.key});

  final academicC = Get.put(AcademicYearController());

  // Warna Utama EduLog (disamakan dengan ClassesScreen)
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
                // --- 1. TOP ACTION BAR (Header Premium) ---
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
                        child: Icon(Icons.calendar_month_rounded, color: primaryBlue, size: 28),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Tahun Ajaran Aktif",
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.slate800,
                                    letterSpacing: -0.5)),
                            SizedBox(height: 4),
                            Text("Kelola periode semester untuk memisahkan data jadwal dan absensi.",
                                style: TextStyle(fontSize: 14, color: AppColors.slate500)),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => academicC.showFormModal(context),
                        icon: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
                        label: const Text("Tambah Periode",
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
                    if (academicC.isLoading.value) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: primaryBlue, strokeWidth: 3,
                        ),
                      );
                    }
                    
                    if (academicC.listData.isEmpty) {
                      return _buildEmptyState();
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(), // Diubah agar bisa scroll di dalam Container
                      padding: const EdgeInsets.only(bottom: 40, left: 16, right: 16),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 380, // Lebar maksimal per card disesuaikan
                        mainAxisExtent: 200,     // Tinggi ditambah untuk menampung Header Gradasi
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemCount: academicC.listData.length,
                      itemBuilder: (context, index) {
                        final item = academicC.listData[index];
                        return _buildYearCard(item);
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
        _buildPatternIcon(Icons.calendar_month_outlined, top: 40, left: 30, angle: -0.2, size: 80),
        _buildPatternIcon(Icons.history_rounded, top: 180, right: 60, angle: 0.3, size: 100),
        _buildPatternIcon(Icons.school_outlined, bottom: 120, left: 50, angle: 0.1, size: 90),
        _buildPatternIcon(Icons.timeline_rounded, bottom: 80, right: 80, angle: -0.4, size: 70),
        _buildPatternIcon(Icons.event_available_rounded, top: 320, left: -20, angle: 0.5, size: 120),
        _buildPatternIcon(Icons.fact_check_outlined, top: 450, right: 20, angle: -0.2, size: 110),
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

  // --- WIDGET: CARD TAHUN AJARAN (PREMIUM) ---
  Widget _buildYearCard(AcademicModel data) {
    bool isActive = data.isActive == true;

    // Warna gradasi: Biru cerah kalau aktif, Abu-abu lembut kalau tidak aktif
    List<Color> gradientColors = isActive 
        ? [const Color(0xFF4facfe), const Color(0xFF00f2fe)] // Active: Ocean Blue
        : [const Color(0xFF9ca3af), const Color(0xFFd1d5db)]; // Inactive: Slate/Grey

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? primaryBlue : Colors.white, // Border biru kalau aktif
          width: isActive ? 2 : 2
        ),
        boxShadow: isActive ? [
          BoxShadow(
              color: primaryBlue.withOpacity(0.2),
              blurRadius: 15,
              spreadRadius: -2,
              offset: const Offset(0, 8))
        ] : [
          BoxShadow(
              color: AppColors.slate300.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: -2,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER COLOR SECTION
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(isActive ? 16 : 18)),
            child: Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              ),
              child: Stack(
                children: [
                  // Watermark Icon Besar
                  Positioned(
                    right: -10,
                    bottom: -20,
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Icon(
                        isActive ? Icons.event_available_rounded : Icons.history_rounded, 
                        size: 90, 
                        color: Colors.white.withOpacity(0.25)
                      ),
                    ),
                  ),
                  // Badge/Tombol Opsi di Kanan Atas
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)
                        ]
                      ),
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 22),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onSelected: (val) {
                          if (val == 'edit') {
                            print("data " + data.nama.toString());
                            academicC.showFormModal(Get.context!, existingData: data);
                          }
                          // Logika delete bisa ditambahkan di sini nantinya
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                              value: 'edit',
                              child: Row(children: [
                                Icon(Icons.edit_rounded, size: 18, color: primaryBlue),
                                const SizedBox(width: 12),
                                const Text("Edit", style: TextStyle(fontWeight: FontWeight.w600))
                              ])),
                          const PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [
                                Icon(Icons.delete_rounded, size: 18, color: Colors.red),
                                SizedBox(width: 12),
                                Text("Hapus", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600))
                              ])),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // INFO TEXT SECTION
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(data.nama!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.slate800,
                          letterSpacing: 0.5)),
                          
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Badge Semester
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: data.semester == 'Ganjil'
                              ? Colors.orange.shade50
                              : Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_stories_rounded, size: 14, 
                                color: data.semester == 'Ganjil' ? Colors.orange.shade700 : Colors.purple.shade700),
                            const SizedBox(width: 6),
                            Text("Semester ${data.semester}",
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: data.semester == 'Ganjil'
                                        ? Colors.orange.shade700
                                        : Colors.purple.shade700)),
                          ],
                        ),
                      ),

                      // Status Aktif/Tidak
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive ? Colors.green : AppColors.slate300,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: isActive ? [
                                  BoxShadow(color: Colors.green.withOpacity(0.5), blurRadius: 4)
                                ] : []
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(isActive ? "Sedang Berjalan" : "Diarsipkan",
                              style: TextStyle(
                                  fontSize: 12,
                                  color: isActive
                                      ? Colors.green.shade700
                                      : AppColors.slate500,
                                  fontWeight: FontWeight.w700)),
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() => Center(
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
            child: Icon(Icons.event_busy_rounded, size: 80, color: AppColors.slate300),
          ),
          const SizedBox(height: 24),
          const Text("Tidak Ada Tahun Ajaran", 
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.slate800, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          const Text("Belum ada data periode akademik yang ditambahkan.",
              style: TextStyle(color: AppColors.slate500, fontSize: 15)),
        ],
      ));
}