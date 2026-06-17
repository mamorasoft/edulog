import 'package:dahsboard_admin_edulog/controller/TeacherController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/TeacherModel.dart';
import 'package:dahsboard_admin_edulog/model/manajemen%20akademik/SubjectModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TeacherListScreen extends StatelessWidget {
  TeacherListScreen({super.key});

  final teacherC = Get.put(TeacherController());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER SECTION ---
        _buildHeaderSection(),
        const SizedBox(height: 24),

        // --- TABLE CARD ---
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
            boxShadow: [
              BoxShadow(
                color: AppColors.slate900.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Table Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  color: AppColors.slate50,
                  border: Border(bottom: BorderSide(color: AppColors.slate200)),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: const Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text("NAMA GURU",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("NIP / ID",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("MATA PELAJARAN",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("KONTAK (HP)",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 1,
                        child: Text("AKSI",
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                  ],
                ),
              ),

              // Table Body
              Obx(() {
                if (teacherC.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.blue),
                    ),
                  );
                }

                // Cek jika total data kosong
                if (teacherC.listTeacher.isEmpty) {
                  return _buildEmptyState(
                      "Belum ada data guru yang terdaftar.");
                }

                // Cek jika data hasil filter kosong
                if (teacherC.filteredList.isEmpty) {
                  return _buildEmptyState(
                      "Tidak ditemukan guru dengan kata kunci '${teacherC.searchKeyword.value}'");
                }

                // Render Paginated List
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: teacherC.paginatedList.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.slate100),
                  itemBuilder: (context, index) {
                    final teacher = teacherC.paginatedList[index];
                    return _buildTeacherRow(context, teacher);
                  },
                );
              }),

              // Pagination Footer
              Obx(() {
                if (!teacherC.isLoading.value &&
                    teacherC.filteredList.isNotEmpty) {
                  return _buildPaginationFooter();
                }
                return const SizedBox.shrink();
              })
            ],
          ),
        ),
      ],
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.slate50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_off_outlined,
                size: 48, color: AppColors.slate300),
          ),
          const SizedBox(height: 16),
          Text(
            "Data Tidak Ditemukan",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.slate700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Master Data Guru",
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.slate800)),
        const SizedBox(height: 4),
        const Text("Kelola data pengajar, mata pelajaran, dan akses akun guru.",
            style: TextStyle(fontSize: 14, color: AppColors.slate500)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              // Search Bar
              Expanded(
                child: Container(
                  height: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search,
                          color: AppColors.slate400, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          onChanged: (value) {
                            teacherC.searchKeyword.value = value;
                            teacherC.currentPage.value =
                                1; // Reset ke hal 1 saat search
                          },
                          decoration: const InputDecoration(
                            hintText: "Cari Nama atau NIP...",
                            hintStyle: TextStyle(
                                color: AppColors.slate400, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(bottom: 4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Filter Mapel
              Container(
                height: 45,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.slate200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: Obx(() => DropdownButton<SubjectModel>(
                        value: teacherC.selectedMatkulFilter.value,
                        icon: const Icon(Icons.keyboard_arrow_down,
                            color: AppColors.slate500),
                        style: const TextStyle(
                            color: AppColors.slate700,
                            fontWeight: FontWeight.w500),
                            hint: const Text("Pilih Mata Pelajaran"),
                        onChanged: (SubjectModel? val) {
                          teacherC.selectedMatkulFilter.value = val!;
                          teacherC.currentPage.value = 1; // Reset ke hal 1
                        },
                        items: teacherC.listSubject
                            .map((e) => DropdownMenuItem<SubjectModel>(
                                  value: e,
                                  child: Text(e.subject ?? "-"),
                                ))
                            .toList(),
                      )),
                ),
              ),
              const SizedBox(width: 12),

              // Action Buttons
              ElevatedButton.icon(
                onPressed: () {
                  Get.snackbar("Info", "Fitur Import Excel akan segera hadir",
                      backgroundColor: AppColors.blue600,
                      colorText: Colors.white);
                },
                icon: const Icon(Icons.upload_file,
                    size: 18, color: AppColors.green600),
                label: const Text("Import Excel",
                    style: TextStyle(
                        color: AppColors.green600,
                        fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  elevation: 0,
                  side: const BorderSide(color: AppColors.slate200),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  teacherC.showAddTeacherDialog(Get.context!);
                },
                icon:
                    const Icon(Icons.person_add, size: 18, color: Colors.white),
                label: const Text("Guru Baru",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue600,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  elevation: 2,
                  shadowColor: AppColors.blue600.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeacherRow(BuildContext context, TeacherModel data) {
    bool isActive = data.isActive ?? true;
    String initials = _getInitials(data.name ?? "-");

    // Warna Avatar Random berdasarkan panjang nama agar konsisten
    List<Color> avatarColors = [
      AppColors.blue50,
      AppColors.green50,
      AppColors.orange50,
      AppColors.purple50
    ];
    List<Color> textColors = [
      AppColors.blue600,
      AppColors.green600,
      AppColors.orange500,
      AppColors.purple600
    ];
    int colorIndex = (data.name?.length ?? 0) % avatarColors.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Name & Avatar Alias
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: avatarColors[colorIndex],
                  radius: 20,
                  child: Text(initials,
                      style: TextStyle(
                          color: textColors[colorIndex],
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.name ?? "-",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.slate800)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.green50
                                : AppColors.orange50,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(isActive ? "Active" : "Non Active",
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? AppColors.green600
                                    : AppColors.orange500)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // NIP
          Expanded(
              flex: 2,
              child: Text(data.nip ?? "-",
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: AppColors.slate600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500))),

          // Mapel Badge
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.blue50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.blue100),
                ),
                child: Text(data.matkul ?? "-",
                    style: const TextStyle(
                        color: AppColors.blue700,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // Phone
          Expanded(
            flex: 2,
            child: Row(
              children: [
                const Icon(Icons.phone_iphone,
                    size: 14, color: AppColors.slate400),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(data.phoneNumber ?? "-",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.slate600)),
                ),
              ],
            ),
          ),

          // Actions
          Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Tooltip(
                      message: "Edit Profil",
                      child: IconButton(
                        onPressed: () {
                          // Future: Implement edit dialog
                          Get.snackbar("Info", "Fitur Edit akan segera hadir",
                              backgroundColor: AppColors.blue600,
                              colorText: Colors.white);
                        },
                        icon: const Icon(Icons.edit_outlined,
                            size: 18, color: AppColors.blue600),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )),
                  const SizedBox(width: 16),
                  Tooltip(
                      message: "Hapus Data",
                      child: IconButton(
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                    title: const Text("Hapus Guru"),
                                    content: Text(
                                        "Yakin ingin menghapus ${data.name}?"),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text("Batal")),
                                      TextButton(
                                          onPressed: () {
                                            Get.back();
                                            if (data.id != null)
                                              teacherC.deleteTeacher(data.id!);
                                          },
                                          child: const Text("Hapus",
                                              style: TextStyle(
                                                  color: Colors.red))),
                                    ],
                                  ));
                        },
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: AppColors.red500),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildPaginationFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.slate100)),
      ),
      child: Obx(() {
        int start =
            ((teacherC.currentPage.value - 1) * teacherC.itemsPerPage) + 1;
        int total = teacherC.filteredList.length;
        int end = (start + teacherC.itemsPerPage - 1).clamp(0, total);

        if (total == 0) start = 0;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Menampilkan $start-$end dari $total Data Guru",
                style:
                    const TextStyle(color: AppColors.slate400, fontSize: 13)),
            Row(
              children: [
                IconButton(
                    onPressed: teacherC.currentPage.value > 1
                        ? () => teacherC.prevPage()
                        : null,
                    icon: Icon(Icons.chevron_left,
                        color: teacherC.currentPage.value > 1
                            ? AppColors.slate600
                            : AppColors.slate300)),
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: AppColors.blue600,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text("${teacherC.currentPage.value}",
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                    onPressed: teacherC.currentPage.value < teacherC.totalPages
                        ? () => teacherC.nextPage()
                        : null,
                    icon: Icon(Icons.chevron_right,
                        color: teacherC.currentPage.value < teacherC.totalPages
                            ? AppColors.slate600
                            : AppColors.slate300)),
              ],
            )
          ],
        );
      }),
    );
  }

  // Helper untuk mendapatkan inisial nama
  String _getInitials(String name) {
    if (name.isEmpty) return "-";
    List<String> nameParts = name.trim().split(" ");
    if (nameParts.length > 1) {
      return "${nameParts[0][0]}${nameParts[1][0]}".toUpperCase();
    } else {
      return name[0].toUpperCase();
    }
  }
}
