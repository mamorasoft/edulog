import 'package:dahsboard_admin_edulog/controller/StudentsController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:dahsboard_admin_edulog/model/StudentsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentListScreen extends StatelessWidget {
  StudentListScreen({super.key});

  // Pastikan import controller sesuai dengan nama file Anda
  final studentC = Get.put(StudentController());

  // Menggunakan RxString untuk search agar reaktif
  String _searchQuery = "";
  String _selectedClassFilter = "Semua Kelas";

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
                        child: Text("NAMA SISWA",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("NISN",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("KELAS",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate500,
                                letterSpacing: 0.5))),
                    Expanded(
                        flex: 2,
                        child: Text("NOMOR HP",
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
                if (studentC.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.blue,
                      ),
                    ),
                  );
                }

                if (studentC.dataSiswa.isEmpty) {
                  return _buildEmptyState(
                      "Belum ada data siswa yang terdaftar.");
                }

                // Filter Data (Search Logic)
                final filteredList = studentC.dataSiswa.where((student) {
                  // Null check & Case insensitive
                  final name = (student.nama ?? "").toLowerCase();
                  final nisn = (student.nisn ?? "").toLowerCase();
                  final query = _searchQuery.toLowerCase();

                  return name.contains(query) || nisn.contains(query);
                }).toList();

                if (filteredList.isEmpty) {
                  return _buildEmptyState(
                      "Tidak ditemukan siswa dengan kata kunci '$_searchQuery'");
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredList.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: AppColors.slate100),
                  itemBuilder: (context, index) {
                    final student = filteredList[index];
                    return _buildStudentRow(context, student);
                  },
                );
              }),

              // Pagination Footer
              Obx(() {
                if (!studentC.isLoading.value &&
                    studentC.dataSiswa.isNotEmpty) {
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
          const Text(
            "Data Kosong",
            style: TextStyle(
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
        const Text("Master Data Siswa",
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.slate800)),
        const SizedBox(height: 4),
        const Text(
            "Kelola data siswa, status perangkat, dan import data massal.",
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
                            // Trigger rebuild pada Obx dengan refresh list controller
                            _searchQuery = value;
                            studentC.dataSiswa.refresh();
                          },
                          decoration: const InputDecoration(
                            hintText: "Cari berdasarkan Nama atau NISN...",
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

              // Filter Dropdown Mockup
              Obx(() {
                return Container(
                  height: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.slate200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ClassesModel>(
                      value: studentC.selectedClass.value,
                      hint: const Text("Semua Kelas"),
                      icon: const Icon(Icons.keyboard_arrow_down,
                          color: AppColors.slate500),
                      onChanged: (val) {
                        studentC.selectedClass.value = val;
                      },
                      items: studentC.classes.map((kelas) {
                        final label =
                            "${kelas.level} - ${kelas.name}"; // bebas format bosku

                        return DropdownMenuItem(
                          value: kelas,
                          child: Text(label),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }),
              const SizedBox(width: 12),

              // Action Buttons
              ElevatedButton.icon(
                onPressed: () {
                  Get.snackbar("Info", "Fitur Import Excel akan segera hadir.",
                      backgroundColor: AppColors.blue600,
                      colorText: Colors.white);
                },
                icon: const Icon(Icons.table_view,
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
                  // Membuka dialog Add Student (tanpa parameter data)
                  studentC.showAddStudentDialog(Get.context!);
                },
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                label: const Text("Siswa Baru",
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

  Widget _buildStudentRow(BuildContext context, StudentsModel data) {
    bool isBound = (data.nomorHp != null && data.nomorHp!.isNotEmpty);

    // Null Safety Display
    String displayName = data.nama ?? "-";
    String displayNisn = data.nisn ?? "-";
    String displayClass = data.className ?? "-";
    String displayGender = data.gender == 'L'
        ? "Laki-laki"
        : (data.gender == 'P' ? "Perempuan" : "-");

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Name & Avatar
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.grey[200],
                  backgroundImage:
                      (data.photo != null && data.photo!.isNotEmpty)
                          ? NetworkImage(data.photo!)
                          : const AssetImage('assets/images/man.png')
                              as ImageProvider,
                  onBackgroundImageError: (_, __) {},
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.slate800)),
                      const SizedBox(height: 2),
                      Text(displayGender,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.slate400)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // NISN
          Expanded(
              flex: 2,
              child: Text(displayNisn,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: AppColors.slate600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500))),

          // Class Badge
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Text(displayClass,
                    style: const TextStyle(
                        color: AppColors.slate600,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // Device Status
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(Icons.phone,
                    size: 16,
                    color: isBound ? AppColors.green500 : AppColors.orange500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(isBound ? data.nomorHp! : "Belum Terdaftar",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          color: isBound
                              ? AppColors.green600
                              : AppColors.orange500,
                          fontWeight: FontWeight.w500)),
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
                  // RESET DEVICE BUTTON
                  Tooltip(
                      message: "Reset Device ID",
                      child: IconButton(
                        onPressed: () {
                          if (!isBound) return;

                          // Konfirmasi Dialog
                          showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                    title: const Text("Reset Device?"),
                                    content: Text(
                                        "Yakin ingin menghapus koneksi device untuk siswa ${data.nama}?"),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text("Batal")),
                                      TextButton(
                                          onPressed: () {
                                            Get.back();
                                            studentC.resetDevice(data.nisn!);
                                          },
                                          child: const Text("Reset",
                                              style:
                                                  TextStyle(color: Colors.red)))
                                    ],
                                  ));
                        },
                        icon: Icon(Icons.phonelink_erase,
                            size: 18,
                            color: isBound
                                ? AppColors.slate400
                                : Colors
                                    .grey[200]), // Disable visual if not bound
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )),
                  const SizedBox(width: 16),

                  // EDIT BUTTON
                  Tooltip(
                      message: "Edit Data",
                      child: IconButton(
                        onPressed: () {
                          // Membuka Dialog Mode Edit
                          studentC.showAddStudentDialog(context,
                              studentData: data);
                        },
                        icon: const Icon(Icons.edit_outlined,
                            size: 18, color: AppColors.blue600),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Menampilkan data siswa",
              style: TextStyle(color: AppColors.slate400, fontSize: 13)),
          Row(
            children: [
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_left,
                      color: AppColors.slate400)),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: AppColors.blue600,
                    borderRadius: BorderRadius.circular(8)),
                child: const Text("1",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 4),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8)),
                child: const Text("2",
                    style: TextStyle(
                        color: AppColors.slate600,
                        fontWeight: FontWeight.bold)),
              ),
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_right,
                      color: AppColors.slate600)),
            ],
          )
        ],
      ),
    );
  }
}
