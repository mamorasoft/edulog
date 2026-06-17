import 'dart:developer';
import 'dart:io';

import 'package:dahsboard_admin_edulog/GlobalsFunctions.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SchoolProfileController extends GetxController {
  final supabase = Supabase.instance.client;
  final authC = Get.find<AuthController>();

  // --- STATE LOADING ---
  var isLoading = false.obs;
  var isSaving = false.obs;
  var isUploadingGallery = false.obs; // State khusus loading upload galeri

  // --- FORM CONTROLLERS (TAB 1) ---
  final nameC = TextEditingController();
  final mottoC = TextEditingController();
  final addressC = TextEditingController();
  final phoneC = TextEditingController();
  final webC = TextEditingController();
  final gmapsC = TextEditingController();
  final visionC = TextEditingController();
  final igC = TextEditingController();
  final tkC = TextEditingController();
  final ytC = TextEditingController();
  final fbC = TextEditingController();

  // --- IMAGES STATE (TAB 1) ---
  Rxn<XFile> logoFile = Rxn<XFile>();
  Rxn<XFile> coverFile = Rxn<XFile>();
  RxnString logoUrl = RxnString();
  RxnString coverUrl = RxnString();

  // --- GALLERY STATE (TAB 2) ---
  RxList<Map<String, dynamic>> galleryList = <Map<String, dynamic>>[].obs;
  final ImagePicker _picker = ImagePicker();

  // Mapping Kategori
  int _mapCategoryToInt(String category) {
    switch (category) {
      case 'Prestasi':
        return 2;
      case 'Ekskul':
        return 3;
      case 'Kegiatan':
        return 1;
      default:
        return 3;
    }
  }

  String _mapIntToCategory(int? id) {
    switch (id) {
      case 2:
        return 'Prestasi';
      case 3:
        return 'Ekskul';
      case 1:
        return 'Kegiatan';
      default:
        return 'Kegiatan';
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (authC.schoolId.value != 0) {
      fetchSchoolData();
      fetchGallery();
    } else {
      Future.delayed(const Duration(seconds: 1), () {
        if (authC.schoolId.value != 0) {
          fetchSchoolData();
          fetchGallery();
        }
      });
    }
  }

  // ===========================================================================
  // 1. FETCH DATA
  // ===========================================================================
  Future<void> fetchSchoolData() async {
    try {
      isLoading(true);
      final schoolData = await supabase
          .from('schools')
          .select()
          .eq('id', authC.schoolId.value)
          .single();

      nameC.text = schoolData['name'] ?? "";
      addressC.text = schoolData['location'] ?? "";
      phoneC.text = schoolData['nomor_telpon'] ?? "";
      webC.text = schoolData['website'] ?? "";
      gmapsC.text = schoolData['rute'] ?? "";

      logoUrl.value = GlobalsFunctions.getImageUrl(schoolData['logo_url']);
      coverUrl.value = schoolData['gedung_sekolah'];

      final profileData = await supabase
          .from('school_profiles')
          .select()
          .eq('school_id', authC.schoolId.value)
          .maybeSingle();

      if (profileData != null) {
        mottoC.text = profileData['description'] ?? "";
        visionC.text = profileData['vision'] ?? "";
        if (profileData['social_media'] != null) {
          final sosmed = profileData['social_media'];
          igC.text = sosmed['instagram'] ?? "";
          fbC.text = sosmed['facebook'] ?? "";
          tkC.text = sosmed['tiktok'] ?? "";
          ytC.text = sosmed['youtube'] ?? "";
        }
      }
    } catch (e) {
      debugPrint("Error Fetch Profile: $e");
    } finally {
      isLoading(false);
    }
  }

  // ===========================================================================
  // 2. FETCH GALLERY
  // ===========================================================================
  Future<void> fetchGallery() async {
    try {
      final response = await supabase
          .from('school_galleries')
          .select()
          .eq('school_id', authC.schoolId.value)
          .eq('is_active', true)
          .order('created_at', ascending: false);

      if (response != null) {
        final List<Map<String, dynamic>> loadedData = [];
        for (var item in response) {
          loadedData.add({
            "id": item['id'],
            "type": (item['media_type'] ?? 'IMAGE').toLowerCase(),
            "url": item['media_url'] ?? "",
            "thumbnail":
                item['image'], // Kolom image dipakai untuk thumbnail video
            "caption": item['caption'] ?? "",
            "category": _mapIntToCategory(item['category']),
            "date": item['created_at'] != null
                ? item['created_at'].toString().substring(0, 10)
                : "-",
            "duration": item['video_duration']
          });
        }
        galleryList.assignAll(loadedData);
      }
    } catch (e) {
      debugPrint("Error Fetch Gallery: $e");
    }
  }

  // ===========================================================================
  // 3. UPLOAD HELPER (GENERIC)
  // ===========================================================================
  Future<String?> _uploadFileToStorage(XFile file, String folderName) async {
    try {
      final bytes = await file.readAsBytes();
      final ext = file.name.split('.').last;

      // Naming convention: folder/school_{id}_{timestamp}.ext
      final fileName =
          "$folderName/school_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

      await supabase.storage.from('absen_siswa').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(upsert: false),
          );

      return fileName;
    } catch (e) {
      debugPrint("Upload Error ($folderName): $e");
      return null;
    }
  }

  // ===========================================================================
  // 4. SAVE PROFILE
  // ===========================================================================
  Future<void> saveProfile() async {
    try {
      isSaving(true);
      String? newLogoUrl = logoUrl.value;
      String? newCoverUrl = coverUrl.value;

      if (logoFile.value != null) {
        final url = await _uploadFileToStorage(logoFile.value!, 'logos');
        if (url != null) newLogoUrl = url;
      }
      if (coverFile.value != null) {
        final url = await _uploadFileToStorage(coverFile.value!, 'covers');
        if (url != null) newCoverUrl = url;
      }

      await supabase.from('schools').update({
        'name': nameC.text,
        'location': addressC.text,
        'nomor_telpon': phoneC.text,
        'website': webC.text,
        'rute': gmapsC.text,
        'logo_url': newLogoUrl,
        'gedung_sekolah': newCoverUrl,
      }).eq('id', authC.schoolId.value);

      final checkProfile = await supabase
          .from('school_profiles')
          .select('id')
          .eq('school_id', authC.schoolId.value)
          .maybeSingle();
      final profileData = {
        'school_id': authC.schoolId.value,
        'description': mottoC.text,
        'vision': visionC.text,
        'mission': visionC.text,
        'social_media': {
          'instagram': igC.text,
          'facebook': fbC.text,
          'tiktok': tkC.text,
          'youtube': ytC.text
        },
        'created_at': DateTime.now().toIso8601String()
      };

      if (checkProfile != null) {
        await supabase
            .from('school_profiles')
            .update(profileData)
            .eq('school_id', authC.schoolId.value);
      } else {
        await supabase.from('school_profiles').insert(profileData);
      }

      logoUrl.value = newLogoUrl;
      coverUrl.value = newCoverUrl;
      logoFile.value = null;
      coverFile.value = null;

      Get.snackbar("Sukses", "Profil sekolah berhasil diperbarui!",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", "Gagal menyimpan data: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isSaving(false);
    }
  }

  // ===========================================================================
  // 5. GALLERY ACTIONS
  // ===========================================================================

  Future<void> addGalleryItem(
      {required String type, // 'image' or 'video'
      required String url, // URL Video (Text)
      required String categoryString,
      required String caption,
      String? duration,
      XFile? videoThumbnailFile, // File Cover Video (Optional)
      XFile? galleryFile // File Foto Galeri Utama (Optional)
      }) async {
    try {
      isUploadingGallery(true); // Loading state

      final categoryInt = _mapCategoryToInt(categoryString);
      final mediaTypeDB = type.toUpperCase();

      String finalMediaUrl = url; // Default ambil dari text field (video)
      String? finalThumbnailUrl; // Default null

      // --- LOGIC UPLOAD FOTO UTAMA (Jika tipe = image) ---
      if (type == 'image' && galleryFile != null) {
        final bytes = await galleryFile.readAsBytes();
        final ext = galleryFile.name.split('.').last;
        final fileName =
            "gallery/img_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

        // Upload Gambar Galeri
        await supabase.storage.from('absen_siswa').uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(upsert: false),
            );

        // Set media_url jadi link hasil upload
        finalMediaUrl =
            supabase.storage.from('absen_siswa').getPublicUrl(fileName);
      }

      // --- LOGIC UPLOAD THUMBNAIL VIDEO (Jika tipe = video) ---
      if (type == 'video' && videoThumbnailFile != null) {
        final bytes = await videoThumbnailFile.readAsBytes();
        final ext = videoThumbnailFile.name.split('.').last;
        final fileName =
            "thumbnails/thumb_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

        // Upload Thumbnail
        await supabase.storage.from('absen_siswa').uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(upsert: false),
            );

        // Set image column jadi link hasil upload thumbnail
        finalThumbnailUrl =
            supabase.storage.from('absen_siswa').getPublicUrl(fileName);
      }

      // --- INSERT DATABASE ---
      final params = {
        'school_id': authC.schoolId.value,
        'media_type': mediaTypeDB,
        'media_url':
            finalMediaUrl, // Link Video (Teks) atau Link Gambar (Upload)
        'image': finalThumbnailUrl, // Link Thumbnail Video (Upload) atau null
        'category': categoryInt,
        'caption': caption,
        'video_duration': duration,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      };

      await supabase.from('school_galleries').insert(params);

      await fetchGallery();
      Get.back(); // Tutup Dialog setelah sukses
      Get.snackbar("Sukses", "Media berhasil ditambahkan",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      debugPrint("Add Gallery Error: $e");
      Get.snackbar("Gagal", "Gagal upload galeri: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isUploadingGallery(false);
    }
  }

  // ===========================================================================
  // 6. UPDATE GALLERY ITEM (EDIT)
  // ===========================================================================
  Future<void> updateGalleryItem({
    required int id,
    required String type, // 'image' or 'video'
    required String
        url, // URL Video (Text) atau URL lama (jika tidak ada file baru)
    required String categoryString,
    required String caption,
    String? duration,
    XFile? videoThumbnailFile, // File Cover Video Baru (Optional)
    XFile? galleryFile, // File Foto Galeri Utama Baru (Optional)
    String? existingMediaUrl, // URL lama media (untuk keep)
    String? existingThumbnailUrl, // URL lama thumbnail (untuk keep)
  }) async {
    try {
      isUploadingGallery(true); // Loading state pakai yang sama

      final categoryInt = _mapCategoryToInt(categoryString);
      final mediaTypeDB = type.toUpperCase();

      String finalMediaUrl = url; // Default dari input text (video)
      String? finalThumbnailUrl = existingThumbnailUrl; // Default keep lama

      // --- LOGIC UPDATE FOTO UTAMA (Jika tipe = image) ---
      if (type == 'image') {
        if (galleryFile != null) {
          // Upload foto baru
          final bytes = await galleryFile.readAsBytes();
          final ext = galleryFile.name.split('.').last;
          final fileName =
              "gallery/img_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

          await supabase.storage.from('absen_siswa').uploadBinary(
                fileName,
                bytes,
                fileOptions: const FileOptions(upsert: false),
              );

          finalMediaUrl =
              supabase.storage.from('absen_siswa').getPublicUrl(fileName);
        } else {
          // Jika tidak ada file baru, pastikan pakai URL lama
          finalMediaUrl = existingMediaUrl ?? "";
        }
      }

      // --- LOGIC UPDATE THUMBNAIL VIDEO (Jika tipe = video) ---
      if (type == 'video') {
        // finalMediaUrl sudah diambil dari parameter 'url' (text input)

        if (videoThumbnailFile != null) {
          // Upload thumbnail baru
          final bytes = await videoThumbnailFile.readAsBytes();
          final ext = videoThumbnailFile.name.split('.').last;
          final fileName =
              "thumbnails/thumb_${authC.schoolId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext";

          await supabase.storage.from('absen_siswa').uploadBinary(
                fileName,
                bytes,
                fileOptions: const FileOptions(upsert: false),
              );

          finalThumbnailUrl =
              supabase.storage.from('absen_siswa').getPublicUrl(fileName);
        }
        // Jika null, finalThumbnailUrl tetap existingThumbnailUrl
      }

      // --- UPDATE DATABASE ---
      final params = {
        'media_type': mediaTypeDB,
        'media_url': finalMediaUrl,
        'image': finalThumbnailUrl,
        'category': categoryInt,
        'caption': caption,
        'video_duration': duration,
        // 'updated_at': DateTime.now().toIso8601String(), // Optional
      };

      await supabase.from('school_galleries').update(params).eq('id', id);

      await fetchGallery();
      Get.back(); // Tutup Dialog setelah sukses
      Get.snackbar("Sukses", "Galeri berhasil diperbarui",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      debugPrint("Update Gallery Error: $e");
      Get.snackbar("Gagal", "Gagal update galeri: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isUploadingGallery(false);
    }
  }

  // Fungsi Delete Gallery
  Future<void> deleteGalleryItem(int id) async {
    try {
      await supabase.from('school_galleries').delete().eq('id', id);
      galleryList.removeWhere((item) => item['id'] == id);
      Get.snackbar("Terhapus", "Item galeri dihapus",
          backgroundColor: AppColors.green600, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", "Gagal menghapus item",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  // --- PICK IMAGE UTILS ---
  void setLogoFile(XFile? file) => logoFile.value = file;
  void setCoverFile(XFile? file) => coverFile.value = file;
}
