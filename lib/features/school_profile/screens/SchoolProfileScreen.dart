import 'dart:io';

import 'package:dahsboard_admin_edulog/controller/SchoolProfileController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';

class SchoolProfileScreen extends StatefulWidget {
  const SchoolProfileScreen({super.key});

  @override
  State<SchoolProfileScreen> createState() => _SchoolProfileScreenState();
}

class _SchoolProfileScreenState extends State<SchoolProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Inject Controller
  final schoolProfilC = Get.put(SchoolProfileController());

  // --- STATE GALLERY FILTER ---
  String _selectedCategoryFilter = "Semua";
  String _selectedSort = "Terbaru";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- FUNGSI PICK IMAGE (LOGO/COVER SEKOLAH) ---
  Future<void> _pickImage({required bool isCover}) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        // Update state di controller
        if (isCover) {
          schoolProfilC.setCoverFile(image);
        } else {
          schoolProfilC.setLogoFile(image);
        }

        Get.snackbar(
            "Sukses", "${isCover ? 'Sampul' : 'Logo'} berhasil dipilih",
            backgroundColor: AppColors.green600,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      Get.snackbar("Error", "Gagal mengambil gambar",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  // Helper Provider Gambar yang Aman
  ImageProvider? _getSafeImageProvider(XFile? file, String? url) {
    if (file != null) {
      if (kIsWeb) {
        return NetworkImage(file.path);
      } else {
        return FileImage(File(file.path));
      }
    }
    if (url != null && url.trim().isNotEmpty) {
      return NetworkImage(url);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Loading State Awal
      if (schoolProfilC.isLoading.value) {
        return SizedBox(
          height: MediaQuery.of(context).size.height - 100,
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.blue600),
          ),
        );
      }

      return Form(
        key: _formKey,
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER SCREEN ---
              _buildHeader(),
              const SizedBox(height: 32),

              // --- CUSTOM TAB BAR ---
              _buildTabBar(),
              const SizedBox(height: 32),

              // --- TAB CONTENT ---
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildGeneralProfileTab(),
                    _buildGalleryTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified, color: AppColors.blue600, size: 28),
                SizedBox(width: 12),
                Text("Profil & Branding Sekolah",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate800)),
              ],
            ),
            SizedBox(height: 8),
            Text(
                "Atur identitas visual sekolah agar terlihat profesional di aplikasi siswa.",
                style: TextStyle(fontSize: 14, color: AppColors.slate500)),
          ],
        ),
        if (_tabController.index == 0)
          Obx(() => ElevatedButton.icon(
                onPressed: schoolProfilC.isSaving.value
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          schoolProfilC.saveProfile();
                        } else {
                          Get.snackbar("Peringatan",
                              "Mohon lengkapi data yang wajib diisi.",
                              backgroundColor: Colors.orange,
                              colorText: Colors.white);
                        }
                      },
                icon: schoolProfilC.isSaving.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle,
                        size: 18, color: Colors.white),
                label: Text(
                    schoolProfilC.isSaving.value
                        ? "Menyimpan..."
                        : "Simpan Perubahan",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue600,
                  elevation: 4,
                  shadowColor: AppColors.blue600.withOpacity(0.4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ))
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 55,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(color: AppColors.slate900.withOpacity(0.02), blurRadius: 10)
        ],
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (index) => setState(() {}),
        indicator: BoxDecoration(
          color: AppColors.blue50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.blue100.withOpacity(0.5)),
        ),
        labelColor: AppColors.blue700,
        unselectedLabelColor: AppColors.slate500,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        tabs: [
          const Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.domain, size: 20),
                SizedBox(width: 8),
                Text("Identitas & Lokasi")
              ],
            ),
          ),
          const Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.collections_bookmark_outlined, size: 20),
                SizedBox(width: 8),
                Text("Galeri Kegiatan")
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 1: GENERAL PROFILE ---
  Widget _buildGeneralProfileTab() {
    final isWide = MediaQuery.of(context).size.width > 1100;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 40),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 380, child: _buildVisualIdentityCard()),
                const SizedBox(width: 32),
                Expanded(child: _buildDetailFormCard()),
              ],
            )
          : Column(
              children: [
                _buildVisualIdentityCard(),
                const SizedBox(height: 32),
                _buildDetailFormCard(),
              ],
            ),
    );
  }

  Widget _buildVisualIdentityCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          // Stack Cover & Logo
          Obx(() {
            final coverImg = _getSafeImageProvider(
              schoolProfilC.coverFile.value,
              schoolProfilC.coverUrl.value,
            );

            final logoImg = _getSafeImageProvider(
              schoolProfilC.logoFile.value,
              schoolProfilC.logoUrl.value,
            );

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Cover Image
                GestureDetector(
                  onTap: () => _pickImage(isCover: true),
                  child: Stack(
                    children: [
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                          color: AppColors.slate100,
                        ),
                        // Gunakan Container + DecorationImage untuk cover agar fit lebih baik
                        child: coverImg != null
                            ? Container(
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                  image: DecorationImage(
                                    image: coverImg,
                                    fit: BoxFit.cover,
                                    onError: (exception, stackTrace) {},
                                  ),
                                ),
                              )
                            : const Center(
                                child: Icon(Icons.wallpaper,
                                    size: 40, color: AppColors.slate300),
                              ),
                      ),
                      // Overlay Gradient
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20)),
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6)
                              ]),
                        ),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                  color: Colors.black45,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.edit,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Logo Circle (MENGGUNAKAN CIRCLE AVATAR SEPERTI HALAMAN SISWA)
                Positioned(
                  bottom: -50,
                  child: GestureDetector(
                    onTap: () => _pickImage(isCover: false),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          padding: const EdgeInsets.all(4), // Border putih
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.slate100,
                            backgroundImage: logoImg,
                            onBackgroundImageError: (exception, stackTrace) {},
                            child: logoImg == null
                                ? const Icon(Icons.school,
                                    size: 40, color: AppColors.slate300)
                                : null,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: AppColors.blue600,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.blue600.withOpacity(0.4),
                                    blurRadius: 6)
                              ]),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 16),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 65),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const Text("Identitas Visual",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.slate800)),
                const SizedBox(height: 8),
                const Text(
                    "Klik ikon kamera atau gambar sampul di atas untuk mengubah tampilan.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                const SizedBox(height: 24),
                const Divider(height: 1, color: AppColors.slate100),

                // File Status List (Listen ke logoUrl dan coverUrl)
                Obx(() => _buildFileStatusTile(
                      "Logo Sekolah",
                      Icons.image,
                      schoolProfilC.logoFile.value,
                      schoolProfilC.logoUrl.value, // Pass URL DB
                      () => schoolProfilC.setLogoFile(null),
                    )),
                Obx(() => _buildFileStatusTile(
                      "Foto Sampul",
                      Icons.wallpaper,
                      schoolProfilC.coverFile.value,
                      schoolProfilC.coverUrl.value, // Pass URL DB
                      () => schoolProfilC.setCoverFile(null),
                    )),
                const SizedBox(height: 16),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFileStatusTile(String title, IconData icon, XFile? file,
      String? dbUrl, VoidCallback onRemove) {
    // Logic teks status yang lebih pintar
    String subtitleText = "Menggunakan default";
    Color subtitleColor = AppColors.slate400;
    bool isDefault = true;

    if (file != null) {
      subtitleText = "File dipilih: ${file.name}";
      subtitleColor = AppColors.green600;
      isDefault = false;
    } else if (dbUrl != null && dbUrl.trim().isNotEmpty) {
      subtitleText = "Gambar tersimpan dari database";
      subtitleColor = AppColors.blue600;
      isDefault = false;
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: AppColors.blue50, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 22, color: AppColors.blue600)),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitleText,
          style: TextStyle(fontSize: 12, color: subtitleColor)),
      trailing: file != null
          ? IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: "Batalkan Pilihan")
          : (isDefault
              ? const SizedBox() // Jika default (placeholder), tidak ada icon
              : const Icon(Icons.check_circle,
                  size: 20,
                  color:
                      AppColors.blue600)), // Jika dari DB, kasih ceklis biru
    );
  }

  Widget _buildDetailFormCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.school, "Identitas Sekolah",
              "Informasi dasar yang tampil di header aplikasi"),
          const SizedBox(height: 24),
          _buildTextField("Nama Resmi Sekolah", schoolProfilC.nameC,
              "Contoh: SMK Negeri 1 Jakarta",
              isRequired: true),
          const SizedBox(height: 20),
          _buildTextField("Slogan / Motto", schoolProfilC.mottoC,
              "Contoh: Berprestasi, Jujur, Disiplin"),
          const SizedBox(height: 20),
          _buildTextField("Visi & Misi", schoolProfilC.visionC,
              "Jelaskan visi misi sekolah secara singkat...",
              maxLines: 4),
          const SizedBox(height: 40),
          _buildSectionHeader(Icons.map, "Lokasi & Kontak",
              "Memudahkan siswa & orang tua menghubungi sekolah"),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _buildTextField("Nomor Telepon", schoolProfilC.phoneC,
                      "(021) xxxx-xxxx",
                      icon: Icons.phone, isRequired: true)),
              const SizedBox(width: 24),
              Expanded(
                  child: _buildTextField("Website Resmi", schoolProfilC.webC,
                      "www.sekolah.sch.id",
                      icon: Icons.language)),
            ],
          ),
          const SizedBox(height: 20),
          _buildTextField("Alamat Lengkap", schoolProfilC.addressC,
              "Jalan, Kelurahan, Kecamatan, Kota",
              icon: Icons.location_on, isRequired: true),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                  child: _buildTextField("Link Google Maps",
                      schoolProfilC.gmapsC, "https://goo.gl/maps/...",
                      icon: Icons.map)),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 28),
                child: ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slate800,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                  icon: const Icon(Icons.open_in_new,
                      color: Colors.white, size: 16),
                  label: const Text("Tes Link",
                      style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
          const SizedBox(height: 40),
          _buildSectionHeader(
              Icons.share, "Media Sosial", "Tautkan akun resmi sekolah"),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _buildTextField(
                      "Instagram", schoolProfilC.igC, "@username",
                      icon: Icons.camera_alt_outlined)),
              const SizedBox(width: 24),
              Expanded(
                  child: _buildTextField(
                      "Facebook Fanpage", schoolProfilC.fbC, "Nama Halaman FB",
                      icon: Icons.facebook)),
            ],
          ),
          const SizedBox(height: 20),
          // --- NEW: YOUTUBE & TIKTOK INPUT ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _buildTextField(
                      "YouTube Channel", schoolProfilC.ytC, "Nama Channel",
                      icon: Icons.video_library_outlined)),
              const SizedBox(width: 24),
              Expanded(
                  child: _buildTextField(
                      "Tiktok", schoolProfilC.tkC, "@username",
                      icon: Icons.tiktok)),
            ],
          ),
        ],
      ),
    );
  }

  // --- TAB 2: GALLERY ---
  Widget _buildGalleryTab() {
    return Column(
      children: [
        // --- TOOLBAR ---
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate200)),
          child: Row(
            children: [
              _buildFilterBadge(
                  "Kategori",
                  _selectedCategoryFilter,
                  ["Semua", "Prestasi", "Ekskul", "Kegiatan"],
                  (val) => setState(() => _selectedCategoryFilter = val!)),
              const SizedBox(width: 16),
              Container(width: 1, height: 24, color: AppColors.slate200),
              const SizedBox(width: 16),
              _buildFilterBadge(
                  "Urutkan",
                  _selectedSort,
                  ["Terbaru", "Terlama"],
                  (val) => setState(() => _selectedSort = val!)),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddMediaDialog(context),
                icon: const Icon(Icons.add_photo_alternate_outlined,
                    size: 18, color: Colors.white),
                label: const Text("Upload Media",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue600,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // --- GALLERY GRID ---
        Expanded(child: Obx(() {
          // Filter Logic from Controller Data
          var filteredGallery = schoolProfilC.galleryList.where((item) {
            if (_selectedCategoryFilter == "Semua") return true;
            return item['category'] == _selectedCategoryFilter;
          }).toList();

          // Sort Logic
          if (_selectedSort == "Terbaru") {
            filteredGallery.sort((a, b) => b['date'].compareTo(a['date']));
          } else {
            filteredGallery.sort((a, b) => a['date'].compareTo(b['date']));
          }

          if (filteredGallery.isEmpty) {
            return Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                          color: AppColors.slate50, shape: BoxShape.circle),
                      child: const Icon(Icons.perm_media_outlined,
                          size: 64, color: AppColors.slate300)),
                  const SizedBox(height: 24),
                  const Text("Belum ada media di kategori ini.",
                      style:
                          TextStyle(color: AppColors.slate500, fontSize: 16))
                ]));
          }

          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 40),
            itemCount: filteredGallery.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 320,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              return _buildGalleryCard(filteredGallery[index]);
            },
          );
        })),
      ],
    );
  }

  Widget _buildGalleryCard(Map<String, dynamic> item) {
    bool isVideo = item['type'] == 'video';
    Color badgeColor;
    Color badgeBg;

    switch (item['category']) {
      case 'Prestasi':
        badgeColor = AppColors.orange500;
        badgeBg = AppColors.orange50;
        break;
      case 'Ekskul':
        badgeColor = AppColors.purple600;
        badgeBg = AppColors.purple50;
        break;
      default:
        badgeColor = AppColors.blue600;
        badgeBg = AppColors.blue50;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(15)),
                  // LOGIC BARU:
                  // Jika video: Tampilkan thumbnail dari field 'thumbnail' (yang diisi link upload tadi).
                  // Jika kosong, tampilkan icon video.
                  child: isVideo
                      ? Image.network(
                          item['thumbnail'] ?? item['url'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, _, __) => Container(
                            color: Colors.black12,
                            child: const Center(
                                child: Icon(Icons.videocam,
                                    color: Colors.grey, size: 40)),
                          ),
                        )
                      : Image.network(item['url'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, _, __) => Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.broken_image))),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(15)),
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.1)
                          ]),
                    ),
                  ),
                ),
                if (isVideo)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 32),
                    ),
                  ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 4)
                        ]),
                    child: Text(item['category'],
                        style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                // Action Buttons (Edit & Delete)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // EDIT BUTTON
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: Colors.white, size: 20),
                        onPressed: () {
                          // Buka Dialog dalam Mode Edit (Passing data item)
                          _showAddMediaDialog(context, itemToEdit: item);
                        },
                        tooltip: "Edit",
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            padding: const EdgeInsets.all(4)),
                      ),
                      const SizedBox(width: 8),
                      // DELETE BUTTON (POPUP CONFIRMATION ADDED)
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.white, size: 20),
                        onPressed: () {
                          // Show Confirmation Dialog
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: Colors.white,
                                surfaceTintColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15)),
                                title: const Text("Hapus Galeri",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                content: const Text(
                                    "Apakah Anda yakin ingin menghapus item ini? Tindakan ini tidak dapat dibatalkan."),
                                actions: [
                                  TextButton(
                                    child: const Text("Batal",
                                        style: TextStyle(
                                            color: AppColors.slate500)),
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8))),
                                    child: const Text("Hapus"),
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Close dialog
                                      schoolProfilC.deleteGalleryItem(
                                          item['id']); // Execute delete
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        tooltip: "Hapus",
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            padding: const EdgeInsets.all(4)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['caption'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.slate800,
                        height: 1.4)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: AppColors.slate400),
                    const SizedBox(width: 6),
                    Text(item['date'],
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.slate500)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- HELPERS & WIDGETS ---

  Widget _buildSectionHeader(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: AppColors.blue50, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.blue600, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate800)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                    const TextStyle(fontSize: 13, color: AppColors.slate500)),
          ],
        )
      ],
    );
  }

  Widget _buildTextField(
      String label, TextEditingController controller, String hint,
      {int maxLines = 1, IconData? icon, bool isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate700)),
            if (isRequired)
              const Text("*",
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: isRequired
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '$label tidak boleh kosong';
                  }
                  return null;
                }
              : null,
          style: const TextStyle(
              color: AppColors.slate800, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: AppColors.slate400,
                fontSize: 14,
                fontWeight: FontWeight.normal),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.slate400, size: 20)
                : null,
            filled: true,
            fillColor: AppColors.slate50.withOpacity(0.5),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slate300)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.slate200)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.blue500, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Colors.redAccent, width: 1)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        )
      ],
    );
  }

  Widget _buildFilterBadge(String label, String value, List<String> items,
      Function(String?) onChanged) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                color: AppColors.slate500,
                fontWeight: FontWeight.w500)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.slate50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.slate200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              icon: const Icon(Icons.keyboard_arrow_down,
                  size: 18, color: AppColors.slate500),
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.slate800,
                  fontWeight: FontWeight.bold),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // --- ADD/EDIT MEDIA DIALOG ---
  void _showAddMediaDialog(BuildContext context,
      {Map<String, dynamic>? itemToEdit}) {
    // Mode Check
    bool isEdit = itemToEdit != null;

    // Initial Values
    String type = isEdit ? itemToEdit!['type'] : 'image';
    String category = isEdit ? itemToEdit!['category'] : 'Kegiatan';

    final captionCtrl =
        TextEditingController(text: isEdit ? itemToEdit!['caption'] : '');
    // Jika video, pre-fill URL. Jika image, URL tidak ditampilkan di input (karena pakai file).
    final urlCtrl = TextEditingController(
        text: (isEdit && type == 'video') ? itemToEdit!['url'] : '');
    final durationCtrl = TextEditingController(
        text: isEdit ? (itemToEdit!['duration'] ?? '') : '');

    // STATE LOKAL DIALOG
    XFile? _selectedMainFile; // Untuk Foto
    XFile? _selectedCoverFile; // Untuk Thumbnail Video

    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();

    showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: 500,
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: dialogFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(isEdit ? "Edit Galeri" : "Upload Galeri Baru",
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.slate800)),
                            IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close,
                                    color: AppColors.slate400))
                          ]),
                      const Divider(height: 32, color: AppColors.slate100),

                      // Tipe Media (Hanya boleh diganti saat Add Baru, saat Edit dilock agar tidak rumit)
                      if (!isEdit) ...[
                        const Text("Tipe Media",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.slate700)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildRadioType("Foto", 'image', type, (v) {
                              setDialogState(() {
                                type = v;
                                // Reset state file saat ganti tipe
                                _selectedMainFile = null;
                                _selectedCoverFile = null;
                              });
                            }),
                            const SizedBox(width: 16),
                            _buildRadioType("Video", 'video', type, (v) {
                              setDialogState(() {
                                type = v;
                                _selectedMainFile = null;
                                _selectedCoverFile = null;
                              });
                            }),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],

                      // --- LOGIC INPUT MEDIA (FILE vs URL) ---
                      if (type == 'image') ...[
                        // FILE PICKER UNTUK FOTO UTAMA
                        const Text("Foto Galeri",
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate700)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final XFile? file = await _picker.pickImage(
                                source: ImageSource.gallery);
                            if (file != null) {
                              setDialogState(() => _selectedMainFile = file);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                                color: AppColors.slate50,
                                border: Border.all(color: AppColors.slate300),
                                borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              children: [
                                Icon(Icons.image,
                                    color: _selectedMainFile != null
                                        ? AppColors.blue600
                                        : AppColors.slate500),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    // Logic Text: Ada File Baru ? Tampilkan Nama : (Edit ? "File Lama Tersimpan" : "Pilih Foto...")
                                    _selectedMainFile != null
                                        ? _selectedMainFile!.name
                                        : (isEdit
                                            ? "Foto Tersimpan (Klik untuk ganti)"
                                            : "Pilih Foto dari Galeri..."),
                                    style: TextStyle(
                                        color: _selectedMainFile != null ||
                                                isEdit
                                            ? AppColors.slate800
                                            : AppColors.slate400,
                                        fontWeight:
                                            _selectedMainFile != null || isEdit
                                                ? FontWeight.bold
                                                : FontWeight.normal),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_selectedMainFile != null || isEdit)
                                  const Icon(Icons.check_circle,
                                      color: AppColors.green600, size: 20)
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        // URL INPUT UNTUK VIDEO (YOUTUBE DLL)
                        _buildTextField("URL Video (YouTube/Link)", urlCtrl,
                            "https://...",
                            icon: Icons.link, isRequired: true),
                        const SizedBox(height: 16),

                        // FILE PICKER UNTUK COVER VIDEO
                        const Text("Cover Video (Thumbnail)",
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate700)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final XFile? file = await _picker.pickImage(
                                source: ImageSource.gallery);
                            if (file != null) {
                              setDialogState(() => _selectedCoverFile = file);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                                color: AppColors.slate50,
                                border: Border.all(color: AppColors.slate300),
                                borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              children: [
                                Icon(Icons.image,
                                    color: _selectedCoverFile != null
                                        ? AppColors.blue600
                                        : AppColors.slate500),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedCoverFile != null
                                        ? _selectedCoverFile!.name
                                        : (isEdit
                                            ? "Thumbnail Tersimpan (Klik untuk ganti)"
                                            : "Pilih Gambar Cover..."),
                                    style: TextStyle(
                                        color: _selectedCoverFile != null ||
                                                isEdit
                                            ? AppColors.slate800
                                            : AppColors.slate400,
                                        fontWeight:
                                            _selectedCoverFile != null || isEdit
                                                ? FontWeight.bold
                                                : FontWeight.normal),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_selectedCoverFile != null || isEdit)
                                  const Icon(Icons.check_circle,
                                      color: AppColors.green600, size: 20)
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField("Durasi", durationCtrl, "Contoh: 05:20",
                            icon: Icons.timer),
                      ],

                      const SizedBox(height: 16),
                      const Text("Kategori",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate700)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                            color: AppColors.slate50,
                            border: Border.all(color: AppColors.slate200),
                            borderRadius: BorderRadius.circular(10)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: category,
                            isExpanded: true,
                            items: ["Prestasi", "Ekskul", "Kegiatan"]
                                .map((e) =>
                                    DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (val) =>
                                setDialogState(() => category = val!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField("Caption", captionCtrl,
                          "Jelaskan tentang media ini...",
                          maxLines: 2, isRequired: true),
                      const SizedBox(height: 32),

                      // TOMBOL SUBMIT
                      Obx(() => SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: schoolProfilC.isUploadingGallery.value
                                  ? null
                                  : () {
                                      if (dialogFormKey.currentState!
                                          .validate()) {
                                        // Validasi File (Hanya Wajib jika Add Baru)
                                        if (!isEdit) {
                                          if (type == 'image' &&
                                              _selectedMainFile == null) {
                                            Get.snackbar("Peringatan",
                                                "Mohon pilih foto terlebih dahulu",
                                                backgroundColor: Colors.orange,
                                                colorText: Colors.white);
                                            return;
                                          }
                                          if (type == 'video' &&
                                              _selectedCoverFile == null) {
                                            Get.snackbar("Peringatan",
                                                "Mohon pilih cover video terlebih dahulu",
                                                backgroundColor: Colors.orange,
                                                colorText: Colors.white);
                                            return;
                                          }
                                        }

                                        if (isEdit) {
                                          // UPDATE EXISTING
                                          schoolProfilC.updateGalleryItem(
                                            id: itemToEdit!['id'],
                                            type: type,
                                            url: type == 'image'
                                                ? ''
                                                : urlCtrl
                                                    .text, // Foto tidak pakai URL teks
                                            categoryString: category,
                                            caption: captionCtrl.text,
                                            duration: type == 'video'
                                                ? durationCtrl.text
                                                : null,
                                            videoThumbnailFile:
                                                _selectedCoverFile,
                                            galleryFile: _selectedMainFile,
                                            existingMediaUrl:
                                                itemToEdit['url'], // Pass URL lama
                                            existingThumbnailUrl: itemToEdit[
                                                'thumbnail'], // Pass Thumb lama
                                          );
                                        } else {
                                          // ADD NEW
                                          schoolProfilC.addGalleryItem(
                                            type: type,
                                            url: type == 'image'
                                                ? ''
                                                : urlCtrl
                                                    .text, // Foto tidak pakai URL teks
                                            categoryString: category,
                                            caption: captionCtrl.text,
                                            duration: type == 'video'
                                                ? durationCtrl.text
                                                : null,
                                            videoThumbnailFile:
                                                _selectedCoverFile,
                                            galleryFile: _selectedMainFile,
                                          );
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.blue600,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10))),
                              child: schoolProfilC.isUploadingGallery.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2))
                                  : Text(
                                      isEdit
                                          ? "Simpan Perubahan"
                                          : "Upload Sekarang",
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                            ),
                          ))
                    ],
                  ),
                ),
              ),
            );
          });
        });
  }

  Widget _buildRadioType(
      String label, String value, String groupValue, Function(String) onTap) {
    bool isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue50 : Colors.white,
          border: Border.all(
              color: isSelected ? AppColors.blue500 : AppColors.slate300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(value == 'image' ? Icons.image : Icons.videocam,
                size: 18,
                color: isSelected ? AppColors.blue600 : AppColors.slate500),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? AppColors.blue700 : AppColors.slate600,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}