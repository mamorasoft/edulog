import 'package:dahsboard_admin_edulog/controller/ClassesController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/model/ClassesModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final controller = Get.put(ClassController());

  // Warna Utama EduLog
  final Color primaryBlue = const Color(0xFF1565C0);
  final Color secondaryBlue = const Color(0xFF42A5F5);
  final Color accentLight = const Color(0xFFE3F2FD);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      Map<int, List<ClassesModel>> groupedClasses = {};

      var displayData = controller.selectedLevelFilter.value == 0
          ? controller.classes
          : controller.classes
              .where((c) => c.level == controller.selectedLevelFilter.value)
              .toList();

      for (var cls in displayData) {
        int level = cls.level ?? 0;
        if (groupedClasses[level] == null) groupedClasses[level] = [];
        groupedClasses[level]!.add(cls);
      }

      var sortedLevels = groupedClasses.keys.toList()..sort();

      // Root Container responsif dengan Stack untuk Background Corak
      return Container(
        height: MediaQuery.of(context).size.height * 0.85,
        constraints: const BoxConstraints(minHeight: 600),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Colors.white, // Warna dasar putih sesuai request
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
                    padding: const EdgeInsets.only(
                        bottom: 24, left: 16, right: 16, top: 16),
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: AppColors.slate200.withOpacity(0.5))),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: primaryBlue.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ]),
                          child: Icon(Icons.class_rounded,
                              color: primaryBlue, size: 28),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Daftar Kelas",
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.slate800,
                                      letterSpacing: -0.5)),
                              SizedBox(height: 4),
                              Text(
                                  "Manajemen dan klasifikasi rombongan belajar sekolah",
                                  style: TextStyle(
                                      fontSize: 14, color: AppColors.slate500)),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _showFormPopup(context),
                          icon: const Icon(Icons.add,
                              size: 20, color: Colors.white),
                          label: const Text("Tambah Kelas",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 18),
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

                  // --- 2. LEVEL CHIPS (Horizontal Filter Modern) ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildLevelFilter(controller),
                  ),

                  const SizedBox(height: 24),

                  // --- 3. LIST PER JENJANG ---
                  Expanded(
                    child: controller.isLoading.value
                        ? Center(
                            child: CircularProgressIndicator(
                                color: primaryBlue, strokeWidth: 3))
                        : displayData.isEmpty
                            ? _buildEmptyState()
                            : ListView.builder(
                                itemCount: sortedLevels.length,
                                padding: const EdgeInsets.only(
                                    bottom: 40, left: 16, right: 16),
                                itemBuilder: (context, index) {
                                  int level = sortedLevels[index];
                                  return _buildLevelSection(
                                      level.toString(), groupedClasses[level]!);
                                },
                              ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // --- WIDGET: EDUCATIONAL BACKGROUND ---
  Widget _buildEducationalBackground() {
    return Stack(
      children: [
        // Menyebar icon bertema pendidikan dengan opacity sangat tipis
        _buildPatternIcon(Icons.school_outlined,
            top: 40, left: 30, angle: -0.2, size: 80),
        _buildPatternIcon(Icons.menu_book_rounded,
            top: 180, right: 60, angle: 0.3, size: 100),
        _buildPatternIcon(Icons.science_outlined,
            bottom: 120, left: 50, angle: 0.1, size: 90),
        _buildPatternIcon(Icons.calculate_outlined,
            bottom: 80, right: 80, angle: -0.4, size: 70),
        _buildPatternIcon(Icons.public,
            top: 320, left: -20, angle: 0.5, size: 120),
        _buildPatternIcon(Icons.biotech,
            top: 450, right: 20, angle: -0.2, size: 110),
        _buildPatternIcon(Icons.architecture_rounded,
            bottom: 300, left: 150, angle: 0.2, size: 80),
        _buildPatternIcon(Icons.history_edu_rounded,
            top: 80, left: 300, angle: -0.1, size: 90),
      ],
    );
  }

  Widget _buildPatternIcon(IconData icon,
      {double? top,
      double? bottom,
      double? left,
      double? right,
      required double angle,
      required double size}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: angle,
        child: Icon(icon,
            size: size,
            color: primaryBlue.withOpacity(0.04)), // Corak biru transparan
      ),
    );
  }

  // --- WIDGET: PER JENJANG SECTION ---
  Widget _buildLevelSection(String level, List<ClassesModel> classes) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.slate200.withOpacity(0.5),
                          blurRadius: 4,
                          offset: const Offset(0, 2))
                    ]),
                child: Row(
                  children: [
                    Icon(Icons.layers_rounded, size: 16, color: primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      "JENJANG $level",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: primaryBlue,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                "${classes.length} Kelas",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tinggi List disesuaikan (240) karena ketambahan Gambar Header
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.only(bottom: 24, top: 4, left: 4, right: 4),
              itemCount: classes.length,
              separatorBuilder: (context, index) => const SizedBox(width: 20),
              itemBuilder: (context, index) => _buildClassCard(classes[index]),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: KARTU KELAS DENGAN WARNA (DYNAMIC GRADIENT) ---
  Widget _buildClassCard(ClassesModel data) {
    // Generate warna dan icon yang konsisten berdasarkan nama kelas
    int hash = data.name!.hashCode.abs();

    // Daftar kombinasi warna premium (Gradient)
    final List<List<Color>> cardGradients = [
      [const Color(0xFF4facfe), const Color(0xFF00f2fe)], // Ocean Blue
      [const Color(0xFFff0844), const Color(0xFFffb199)], // Fire Red
      [const Color(0xFF43e97b), const Color(0xFF38f9d7)], // Mint Green
      [const Color(0xFFfa709a), const Color(0xFFfee140)], // Sunset Pink
      [const Color(0xFF667eea), const Color(0xFF764ba2)], // Royal Purple
      [const Color(0xFFf6d365), const Color(0xFFfda085)], // Peach Yellow
    ];

    // Daftar icon watermark pendidikan untuk header kartu
    final List<IconData> cardIcons = [
      Icons.science_rounded,
      Icons.calculate_rounded,
      Icons.auto_stories_rounded,
      Icons.public_rounded,
      Icons.architecture_rounded,
      Icons.biotech_rounded,
    ];

    final gradient = cardGradients[hash % cardGradients.length];
    final bgIcon = cardIcons[hash % cardIcons.length];

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate300.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER COLOR SECTION
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Container(
              height: 110,
              width: double.infinity,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )),
              child: Stack(
                children: [
                  // Watermark Icon Besar di Kanan Bawah Header
                  Positioned(
                    right: -15,
                    bottom: -25,
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Icon(bgIcon,
                          size: 110, color: Colors.white.withOpacity(0.25)),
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
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4)
                          ]),
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert_rounded,
                            color: Colors.white, size: 22),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        onSelected: (val) {
                          if (val == 'edit') {
                            _showFormPopup(context, existingData: data);
                          }
                          if (val == 'delete') {
                            _showDeleteConfirm(data.id!, data.name!);
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(children: [
                              Icon(Icons.edit_rounded,
                                  size: 18, color: primaryBlue),
                              const SizedBox(width: 12),
                              const Text("Edit Kelas",
                                  style: TextStyle(fontWeight: FontWeight.w600))
                            ]),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(children: [
                              Icon(Icons.delete_rounded,
                                  color: Colors.red, size: 18),
                              SizedBox(width: 12),
                              Text("Hapus Kelas",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600))
                            ]),
                          ),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.name ?? "Kelas Tidak Bernama",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate800)),
                      const SizedBox(height: 4),
                      Text("Kelas / Rombel Aktif",
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),

                  // Badge Jurusan (Major)
                  if (data.major != null && data.major!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: accentLight,
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.school_rounded,
                              size: 14, color: primaryBlue),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(data.major!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: primaryBlue)),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.slate100,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.menu_book_rounded,
                              size: 14, color: AppColors.slate500),
                          SizedBox(width: 6),
                          Text("Reguler / Umum",
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.slate600,
                                  fontWeight: FontWeight.w700)),
                        ],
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

  // --- POPUP: CREATE & EDIT FORM ---
  void _showFormPopup(BuildContext context, {ClassesModel? existingData}) {
    bool isEdit = existingData != null;
    final nameCtrl = TextEditingController(text: existingData?.name ?? "");
    final majorCtrl = TextEditingController(text: existingData?.major ?? "");
    controller.levelVal.value = existingData?.level;
    
    // Add validation key
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 30,
                      spreadRadius: -5)
                ]),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isEdit
                              ? Colors.orange.withOpacity(0.1)
                              : accentLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          isEdit ? Icons.edit_document : Icons.add_box_rounded,
                          color: isEdit ? Colors.orange : primaryBlue,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                            isEdit ? "Edit Data Kelas" : "Tambah Kelas Baru",
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.slate800,
                                letterSpacing: -0.5)),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: AppColors.slate50,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon:
                              const Icon(Icons.close, color: AppColors.slate500),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 32),
                  _label("Nama Kelas", required: true),
                  TextFormField(
                      controller: nameCtrl,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      decoration: _inputDecoration(
                          "Misal: X RPL 1", Icons.meeting_room_outlined),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama kelas tidak boleh kosong';
                        }
                        if (value.trim().length < 2) {
                          return 'Nama kelas terlalu pendek';
                        }
                        return null;
                      },
                  ),
                  const SizedBox(height: 20),
                  _label("Jenjang (Level)", required: true),
                  Obx(() {
                    return DropdownButtonFormField<int>(
                        value: controller.levelVal.value,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.slate400),
                        decoration: _inputDecoration("", Icons.layers_outlined),
                        items: controller
                            .getClassRangeFromSchoolName(
                                controller.authC.schoolName.value!)
                            .map((l) => DropdownMenuItem(
                                value: l,
                                child: Text("Level $l",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600))))
                            .toList(),
                        validator: (value) => value == null ? 'Pilih jenjang kelas' : null,
                        onChanged: (v) {
                          setModalState(() => controller.levelVal.value = v!);
                        });
                  }),
                  const SizedBox(height: 20),
                  _label("Jurusan / Peminatan", required: false),
                  TextFormField(
                      controller: majorCtrl,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      decoration: _inputDecoration(
                          "Misal: Rekayasa Perangkat Lunak",
                          Icons.science_outlined)),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            side: const BorderSide(
                                color: AppColors.slate300, width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text("Batal",
                              style: TextStyle(
                                  color: AppColors.slate600,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                                // Form is valid, proceed with saving
                                final success = await controller.saveClass(
                                  id: existingData?.id,
                                  name: nameCtrl.text.trim(),
                                  level: controller.levelVal.value!,
                                  major: majorCtrl.text.trim(),
                                );
                                if (success && context.mounted) {
                                  Navigator.pop(ctx);
                                }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            elevation: 4,
                            shadowColor: primaryBlue.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(isEdit ? "Simpan Perubahan" : "Simpan Data",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER UI ---
  Widget _buildLevelFilter(ClassController ctrl) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: controller
            .getClassRangeFromSchoolName(controller.authC.schoolName.value!)
            .map((l) {
          bool isSelected = ctrl.selectedLevelFilter.value == l;
          return GestureDetector(
            onTap: () => ctrl.selectedLevelFilter.value = l,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: isSelected ? primaryBlue : AppColors.slate200,
                    width: 1.5),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: primaryBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4))
                      ]
                    : [
                        BoxShadow(
                            color: AppColors.slate200.withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 2))
                      ],
              ),
              child: Text(l == 0 ? "Semua Jenjang" : "Level $l",
                  style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.slate600,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      fontSize: 14)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: RichText(
        text: TextSpan(
            text: text,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AppColors.slate700),
            children: [
              if (required)
                const TextSpan(text: " *", style: TextStyle(color: Colors.red))
            ]),
      ));

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: AppColors.slate400, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: AppColors.slate400, size: 22),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.slate200, width: 1.5)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.slate200, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryBlue, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      );

  void _showDeleteConfirm(int id, String name) {
    Get.dialog(Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.delete_forever_rounded,
                  color: Colors.red, size: 48),
            ),
            const SizedBox(height: 24),
            const Text("Hapus Kelas?",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.slate800)),
            const SizedBox(height: 12),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                  style: const TextStyle(
                      color: AppColors.slate500, height: 1.5, fontSize: 15),
                  children: [
                    const TextSpan(text: "Anda yakin ingin menghapus kelas "),
                    TextSpan(
                        text: "\"$name\"",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate700)),
                    const TextSpan(
                        text: "? Data yang dihapus tidak dapat dikembalikan."),
                  ]),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(
                          color: AppColors.slate300, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Batal",
                        style: TextStyle(
                            color: AppColors.slate600,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.deleteClass(id);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        elevation: 4,
                        shadowColor: Colors.red.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text("Ya, Hapus",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    ));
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
                  BoxShadow(
                      color: AppColors.slate200.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10))
                ]),
            child: const Icon(Icons.folder_off_rounded,
                size: 80, color: AppColors.slate300),
          ),
          const SizedBox(height: 24),
          const Text("Tidak Ada Data Kelas",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.slate800,
                  letterSpacing: -0.5)),
          const SizedBox(height: 8),
          const Text("Belum ada data kelas yang didaftarkan untuk jenjang ini.",
              style: TextStyle(color: AppColors.slate500, fontSize: 15)),
        ],
      ));
}