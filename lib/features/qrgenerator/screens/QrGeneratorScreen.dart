import 'dart:math';
import 'package:dahsboard_admin_edulog/GlobalsFunctions.dart';
import 'package:dahsboard_admin_edulog/controller/QrCodeController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrGeneratorScreen extends StatelessWidget {
  QrGeneratorScreen({super.key});

  final qrcodeC = Get.put(QrCodeController());

  String _schoolName = "SMK Negeri 1 EduLog";
  String _schoolKey = "SCH-8291-AN23-KL99";
  late TextEditingController _nameController;

  // --- BRAND COLORS (Sesuai Halaman Login) ---
  final Color primaryBlue = const Color(0xFF1565C0);
  final Color secondaryBlue = const Color(0xFF42A5F5);
  final Color deepBlue = const Color(0xFF0D47A1);

  // void _generateFullConfig() {
  //   _autoGenerateSchoolName();
  //   _regenerateKey();
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: const Text("Identitas Sekolah Berhasil Diperbarui!"),
  //       backgroundColor: AppColors.green600,
  //       behavior: SnackBarBehavior.floating,
  //     ),
  //   );
  // }

  // --- UI BUILDER ---
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 1100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Header
        Row(
          children: [
            const Icon(Icons.qr_code_scanner_rounded,
                size: 28, color: AppColors.slate800),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Identitas Digital",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate800)),
                Text("Kelola QR Code dan Token akses siswa",
                    style: TextStyle(fontSize: 13, color: AppColors.slate500)),
              ],
            ),
          ],
        ),

        const SizedBox(height: 32),

        isWide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // KIRI: PREVIEW DEVICE (40%)
                    Expanded(flex: 4, child: _buildPosterPreviewCard()),
                    const SizedBox(width: 32),
                    // KANAN: CONFIG PANEL (60%)
                    Expanded(flex: 6, child: _buildConfigPanel()),
                  ],
                ),
              )
            : Column(
                children: [
                  _buildPosterPreviewCard(),
                  const SizedBox(height: 32),
                  _buildConfigPanel(),
                ],
              ),
      ],
    );
  }

  // --- WIDGET: POSTER PREVIEW (DEVICE MOCKUP) ---
  Widget _buildPosterPreviewCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, // Putih Bersih
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background Decor (Subtle)
          // Positioned(
          //   top: -100, left: -100,
          //   child: Container(
          //     width: 300, height: 300,
          //     decoration: BoxDecoration(
          //       shape: BoxShape.circle,
          //       gradient: RadialGradient(colors: [AppColors.blue50, Colors.transparent]),
          //     ),
          //   ),
          // ),

          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                // Live Preview Label
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tablet_mac,
                          color: AppColors.slate600, size: 14),
                      SizedBox(width: 8),
                      Text("DEVICE PREVIEW",
                          style: TextStyle(
                              color: AppColors.slate600,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // TABLET FRAME MOCKUP
                _buildMobileQrCode(),

                const SizedBox(height: 24),
                // Action underneath
                TextButton.icon(
                  onPressed: () {
                    GlobalsFunctions.generateSchoolQrPdf(
                      
                        address: qrcodeC.authC.schoolAddress.value,
                        authCode: qrcodeC.authC.schoolCode.value!,
                        schoolName: qrcodeC.schoolName.value.text);
                  },
                  icon: const Icon(Icons.download_rounded,
                      color: AppColors.slate500, size: 20),
                  label: const Text("Download Desain Cetak",
                      style: TextStyle(color: AppColors.slate600)),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileQrCode() {
    return Expanded(
      child: Center(
        child: AspectRatio(
          aspectRatio: 3 / 4, // Tablet Ratio
          child: Container(
            decoration: BoxDecoration(
                color: Colors.black, // Bezel Tablet
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 15))
                ]),
            padding: const EdgeInsets.all(12), // Bezel thickness
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white, // Screen
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Mockup Status Bar
                  Container(
                    height: 24,
                    color: AppColors.slate50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("09:41",
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.slate800)),
                        Row(
                          children: const [
                            Icon(Icons.wifi,
                                size: 12, color: AppColors.slate800),
                            SizedBox(width: 4),
                            Icon(Icons.battery_full,
                                size: 12, color: AppColors.slate800),
                          ],
                        )
                      ],
                    ),
                  ),

                  // Screen Content
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [deepBlue, primaryBlue],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.school,
                                size: 32, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text("LOGIN SISWA",
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Obx(() {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(qrcodeC.schoolName.value.text,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            );
                          }),
                          const SizedBox(height: 24),

                          // QR Code on Screen
                          Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10)
                                ],
                              ),
                              child: SizedBox(
                                  width: 200,
                                  height: 200,
                                  child: Obx(() {
                                    return QrImageView(
                                      data: qrcodeC.authC.schoolCode.value!,
                                      version: QrVersions.auto,
                                      size: 140,
                                      backgroundColor: Colors.white,
                                    );
                                  }))),
                          const SizedBox(height: 24),
                          const Text("Scan menggunakan aplikasi EduLog",
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),

                  // Mockup Home Indicator
                  Container(
                    height: 16,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2))),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET: CONFIG PANEL (CLEAN WHITE) ---
  Widget _buildConfigPanel() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Konfigurasi Sekolah",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: deepBlue)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: AppColors.green50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.green50)),
                child: Row(
                  children: [
                    Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                            color: AppColors.green600, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    const Text("Sistem Aktif",
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green600)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 32),

          // INPUT NAMA SEKOLAH
          _buildFieldLabel("NAMA INSTANSI / SEKOLAH"),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                    color: AppColors.slate900.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
            ),
            child: TextField(
              controller: qrcodeC.schoolName.value,
              enabled: false, // Simulasi terkunci
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                  fontSize: 15),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.slate50,
                prefixIcon: Icon(Icons.domain_rounded, color: primaryBlue),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.lock_outline_rounded,
                      color: AppColors.slate400),
                  onPressed: () {},
                  tooltip: "Hubungi Super Admin untuk ubah nama",
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ),

          const SizedBox(height: 32),
          const Divider(height: 1, color: AppColors.slate100),
          const SizedBox(height: 32),

          // TOKEN AREA
          _buildFieldLabel("TOKEN AKSES (SECRET KEY)"),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.blue50.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.blue100),
            ),
            child: Column(
              children: [
                Obx(() {
                  return Row(
                    children: [
                      Expanded(
                        child: Text(qrcodeC.code.value!,
                            style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: deepBlue,
                                letterSpacing: 1)),
                      ),
                      IconButton(
                        onPressed: qrcodeC.copyKey,
                        icon: Icon(Icons.copy_rounded, color: primaryBlue),
                        tooltip: "Salin Token",
                      )
                    ],
                  );
                }),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: AppColors.slate500),
                    SizedBox(width: 8),
                    Text("Digunakan untuk Login aplikasi siswa.",
                        style:
                            TextStyle(fontSize: 12, color: AppColors.slate500)),
                  ],
                )
              ],
            ),
          ),

          const Spacer(),

          // ACTION BUTTONS
          Row(
            children: [
              // Expanded(
              //   child: OutlinedButton(
              //     onPressed: () => qrcodeC.autoGenerateSchoolName(),
              //     // Fitur acak nama untuk demo
              //     style: OutlinedButton.styleFrom(
              //       padding: const EdgeInsets.symmetric(vertical: 20),
              //       side: const BorderSide(color: AppColors.slate300),
              //       shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(12)),
              //     ),
              //     child: Text("Acak Nama Demo",
              //         style: TextStyle(
              //             color: AppColors.slate600,
              //             fontWeight: FontWeight.bold)),
              //   ),
              // ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    qrcodeC.showGenerateConfirmation();
                    // qrcodeC.regenerateKey();
                  },
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  label: const Text("GENERATE TOKEN BARU",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 4,
                    shadowColor: primaryBlue.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(label,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.slate500,
            letterSpacing: 1.2));
  }
}
