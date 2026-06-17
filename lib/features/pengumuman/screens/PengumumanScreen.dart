import 'dart:developer';

import 'package:dahsboard_admin_edulog/controller/PengumumanController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/features/pengumuman/screens/PengumumanDetail.dart';
import 'package:dahsboard_admin_edulog/model/StudentsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PengumumanScreen extends StatelessWidget {
  PengumumanScreen({super.key});

  final notifC = Get.put(PengumumanController());

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 1000;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HEADER ---
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.slate900.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 4))
                ]),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.blue50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.blue100)),
                  child: const Icon(Icons.campaign_rounded,
                      size: 28, color: AppColors.blue600),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Broadcast Pengumuman",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate800)),
                    Text(
                        "Kirim notifikasi, berita, atau lampiran ke siswa/guru.",
                        style:
                            TextStyle(fontSize: 13, color: AppColors.slate500)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // --- CONTENT ---
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildComposeForm()),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _buildHistoryList()),
                  ],
                )
              : Column(
                  children: [
                    _buildComposeForm(),
                    const SizedBox(height: 24),
                    _buildHistoryList(),
                  ],
                )
        ],
      ),
    );
  }

  // --- FORM COMPONENT ---
  Widget _buildComposeForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Formulir Pesan Baru",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate800)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.blue50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.blue100)),
                child: const Text("Draft Mode",
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blue600)),
              )
            ],
          ),
          const Divider(height: 32, color: AppColors.slate100),

          // KATEGORI
          const Text("Kategori Pesan",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Obx(() {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                    isExpanded: true,
                    value: notifC.selectedCategory.value,
                    items: notifC.categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (dynamic val) {
                      notifC.selectedCategory.value = val;
                    }),
              );
            }),
          ),

          const SizedBox(height: 16),

          // TARGET SELECTION
          const Text("Target Penerima",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 13)),
          const SizedBox(height: 12),

          Obx(() {
            return Row(
              children: [
                _buildRadioTarget("all", "Semua", Icons.groups_rounded),
                const SizedBox(width: 12),
                _buildRadioTarget("class", "Kelas", Icons.meeting_room_rounded),
                const SizedBox(width: 12),
                _buildRadioTarget("student", "Siswa", Icons.person_rounded),
              ],
            );
          }),

          // DYNAMIC INPUT BASED ON TARGET
          Obx(() {
            if (notifC.targetType.value != 'class') {
              return const SizedBox.shrink();
            }

            return Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate300),
                      borderRadius: BorderRadius.circular(12)),
                  child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text("Pilih Kelas Tujuan"),
                    value: notifC.selectedClass!.value,
                    items: notifC.classes
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (dynamic val) {
                      notifC.selectedClass!.value = val;
                    },
                  )),
                ),
              ],
            );
          }),

          Obx(() {
            if (notifC.targetType.value != 'student') {
              return const SizedBox.shrink();
            }

            return Column(
              children: [
                const SizedBox(height: 16),
                // Student Suggestions
                LayoutBuilder(builder: (context, constraints) {
                  return Autocomplete<StudentsModel>(
                    displayStringForOption: (StudentsModel option) {
                      return option.nama ?? '';
                    },
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text == '') {
                        return const Iterable<StudentsModel>.empty();
                      }
                      return notifC.listStudents.where((StudentsModel option) {
                        return option.nama!
                            .toLowerCase()
                            .contains(textEditingValue.text.toLowerCase());
                      });
                    },
                    onSelected: (StudentsModel selection) {
                      if (!notifC.selectedStudents.contains(selection)) {
                        notifC.selectedStudents.add(selection);
                        notifC.currentStudents.add(
                            "school_${selection.idSchool}_student_${selection.id}");
                        log("student " + notifC.currentStudents.toString());
                      }
                      notifC.studentSearchController.clear();
                    },
                    fieldViewBuilder:
                        (context, textController, focusNode, onFieldSubmitted) {
                      // Sync controller agar bisa diclr
                      if (textController.text !=
                          notifC.studentSearchController.text) {
                        textController.text =
                            notifC.studentSearchController.text;
                      }
                      return TextField(
                        controller: textController,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          hintText: "Ketik nama siswa...",
                          prefixIcon: const Icon(Icons.search,
                              color: AppColors.slate400),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: AppColors.slate300)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      );
                    },
                  );
                }),

                Obx(() {
                  return Column(
                    children: [
                      const SizedBox(height: 8),
                      // Selected Chips
                      if (notifC.selectedStudents.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: notifC.selectedStudents
                              .map((student) => Chip(
                                    label: Text(student.nama!,
                                        style: const TextStyle(fontSize: 11)),
                                    backgroundColor: AppColors.blue50,
                                    deleteIcon:
                                        const Icon(Icons.close, size: 14),
                                    onDeleted: () {
                                      notifC.selectedStudents.remove(student);
                                    },
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        side: const BorderSide(
                                            color: AppColors.blue100)),
                                  ))
                              .toList(),
                        ),
                    ],
                  );
                }),
              ],
            );
          }),

          const SizedBox(height: 24),

          // TITLE INPUT
          const Text("Judul Pengumuman",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: notifC.titleController,
            decoration: InputDecoration(
              hintText: "Contoh: Pemberitahuan Libur...",
              filled: true,
              fillColor: AppColors.slate50,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.slate200)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.slate200)),
            ),
          ),

          const SizedBox(height: 16),

          // CONTENT INPUT
          const Text("Isi Pesan",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: notifC.contentController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Tulis detail pengumuman di sini...",
              filled: true,
              fillColor: AppColors.slate50,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.slate200)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.slate200)),
            ),
          ),

          const SizedBox(height: 20),

          // ATTACHMENT SECTION (UPDATED)
          const Text("Lampiran (Gambar/Dokumen)",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 13)),
          const SizedBox(height: 8),

          Obx(() {
            final file = notifC.pickedFile.value;

            return InkWell(
              onTap: () {
                notifC.pickFile();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        file != null ? AppColors.green500 : AppColors.slate300,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: file != null
                            ? AppColors.green50
                            : AppColors.slate100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        file != null
                            ? Icons.check_circle_rounded
                            : Icons.attach_file_rounded,
                        size: 20,
                        color: file != null
                            ? AppColors.green600
                            : AppColors.slate600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file != null
                                ? file.name
                                : "Klik untuk Upload Lampiran",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: file != null
                                  ? AppColors.slate800
                                  : AppColors.slate600,
                              fontSize: 13,
                            ),
                          ),
                          if (file != null)
                            Text(
                              "Ukuran: ${(file.size / 1024).toStringAsFixed(1)} KB",
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.slate500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (file != null)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.red500,
                        ),
                        onPressed: () {
                          notifC.pickedFile.value = null;
                        },
                        tooltip: "Hapus Lampiran",
                      ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 32),

          // SEND BUTTON
          Obx(() {
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (notifC.isPressed.value) {
                    return;
                  }
                  // TODO: Panggil fungsi kirim di controller
                  notifC.sendAnnouncement();
                },
                icon: notifC.isPressed.value
                    ? const SizedBox.shrink()
                    : const Icon(Icons.send_rounded,
                        size: 20, color: Colors.white),
                label: notifC.isPressed.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : const Text("KIRIM SEKARANG",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue600,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  shadowColor: AppColors.blue600.withOpacity(0.4),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRadioTarget(String val, String label, IconData icon) {
    bool isSelected = notifC.targetType.value == val;
    return Expanded(
        child: GestureDetector(
      onTap: () {
        notifC.targetType.value = val;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue50 : Colors.white,
          border: Border.all(
              color: isSelected ? AppColors.blue500 : AppColors.slate200,
              width: isSelected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: isSelected ? AppColors.blue600 : AppColors.slate400,
                size: 24),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:
                        isSelected ? AppColors.blue700 : AppColors.slate500)),
          ],
        ),
      ),
    ));
  }

  // --- HISTORY COMPONENT ---
  Widget _buildHistoryList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(color: AppColors.slate900.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Riwayat Terkirim",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate800)),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.history_rounded,
                      color: AppColors.slate500, size: 20),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.slate100),

          Obx(() {
            if (notifC.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.blue600),
                ),
              );
            }
            if (notifC.listNotif.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 48, color: AppColors.slate300),
                      const SizedBox(height: 12),
                      const Text("Belum ada pengumuman",
                          style: TextStyle(color: AppColors.slate500)),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: notifC.listNotif.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: AppColors.slate100),
              itemBuilder: (context, index) {
                final item = notifC.listNotif[index];

                // Badge Styles
                Color badgeColor = AppColors.slate500;
                Color badgeBg = AppColors.slate100;

                switch (item.category) {
                  case 'Penting':
                    badgeColor = AppColors.red600;
                    badgeBg = AppColors.red50;
                    break;
                  case 'Akademik':
                    badgeColor = AppColors.blue600;
                    badgeBg = AppColors.blue50;
                    break;
                  default:
                    badgeColor = AppColors.green600;
                    badgeBg = AppColors.green50;
                }

                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(6)),
                            child: Text(item.category ?? 'Akademik',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: badgeColor)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text("•  ${item.target}",
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.slate400,
                                    fontWeight: FontWeight.w500)),
                          ),
                          Text(item.createdAt ?? '-',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.slate400)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(item.title ?? '-',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.slate800)),
                      const SizedBox(height: 6),
                      Text(item.subtitle ?? '-',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.slate500,
                              height: 1.5)),
                      if (item.attachmentUrl != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.attach_file,
                                  size: 14, color: AppColors.blue600),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(item.attachmentUrl!,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.blue600,
                                        fontStyle: FontStyle.italic)),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.slate200,
                            child: Icon(Icons.person,
                                size: 12, color: AppColors.slate500),
                          ),
                          const SizedBox(width: 6),
                          const Text("Admin Sekolah",
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slate500,
                                  fontWeight: FontWeight.bold)),
                          const Spacer(),
                          InkWell(
                            onTap: () {},
                            child: const Text("Lihat Detail",
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.blue600)),
                          )
                        ],
                      )
                    ],
                  ),
                );
              },
            );
          }),

          // View All Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Get.to(() => PengumumanDetail());
                },
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slate200),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: const Text("Lihat Semua Riwayat",
                    style: TextStyle(
                        color: AppColors.slate600,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          )
        ],
      ),
    );
  }
}
