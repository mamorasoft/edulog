import 'package:dahsboard_admin_edulog/controller/LoginController.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final controller = Get.put(LoginController());

  // --- EDULOG CLASSIC THEME ---
  final Color primaryBrand = const Color(0xFF1565C0); // EduLog Primary Blue
  final Color darkBrand = const Color(0xFF0D47A1); // EduLog Deep Blue
  final Color accentBrand = const Color(0xFF42A5F5); // EduLog Secondary Blue
  final Color surfaceColor = const Color(0xFFF8FAFC); // Slate 50 (Background Kanan Lebih Bersih)
  final Color textDark = const Color(0xFF0F172A); // Slate 900

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1000;

    return Scaffold(
      backgroundColor: Colors.white,
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
    );
  }

  // ===========================================================================
  // 1. DESKTOP LAYOUT (MODERN SPLIT + CARD)
  // ===========================================================================
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // --- LEFT SIDE: BRANDING AREA (45%) ---
        Expanded(
          flex: 9, 
          child: Container(
            color: darkBrand,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Abstract Background (NO IMAGE)
                _buildLeftBackground(),
                
                // Content Overlay
                Container(
                  padding: const EdgeInsets.all(60),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top: Logo Text
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24)
                            ),
                            child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          const Text(
                            "EduLog Admin",
                            style: TextStyle(
                              color: Colors.white, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 20,
                              letterSpacing: 0.5
                            ),
                          ),
                        ],
                      ),

                      // Middle: Hero Text
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Welcome to\nEduLog Admin.",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              letterSpacing: -1,
                            ),
                          ),
                          SizedBox(height: 24),
                          Text(
                            "Platform manajemen sekolah terpadu untuk\nmemantau aktivitas akademik secara real-time dan akurat.",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),

                      // Bottom: Copyright
                      const Text(
                        "© 2026 EduLog System",
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // --- RIGHT SIDE: FORM AREA (55%) ---
        Expanded(
          flex: 11,
          child: Container(
            color: surfaceColor, // Background abu-abu muda
            child: Stack(
              children: [
                // 1. DECORATION: Modern Plus Grid Pattern (Ganti corak bulat/edukasi)
                Positioned.fill(
                  child: CustomPaint(
                    painter: PlusGridPainter(
                      color: Colors.black.withOpacity(0.05), // Warna samar
                    ),
                  ),
                ),

                // 2. MAIN CARD FORM (Centered)
                Center(
                  child: Container(
                    width: 450,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF64748B).withOpacity(0.1), // Shadow lebih soft
                          blurRadius: 60,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 2), // White border stroke
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Form
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: primaryBrand.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                "assets/images/logolauncherfix.png",
                                width: 32,
                                height: 32,
                                errorBuilder: (_, __, ___) => Icon(Icons.dashboard_rounded, color: primaryBrand, size: 28),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Selamat Datang",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                Text(
                                  "Masuk ke dashboard",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 32),

                        // Form Fields
                        _buildModernForm(),
                      ],
                    ),
                  ),
                ),
                
                // 3. COPYRIGHT FOOTER
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      "© 2026 PT EduLog Teknologi Indonesia",
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. MOBILE LAYOUT
  // ===========================================================================
  Widget _buildMobileLayout() {
    return Stack(
      children: [
        // Header Background
        Container(
          height: 350,
          width: double.infinity,
          decoration: BoxDecoration(
            color: darkBrand,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [darkBrand, primaryBrand],
            ),
          ),
          child: _buildLeftBackground(),
        ),
        
        // Content
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Mobile Logo Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24)
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                "EduLog Admin",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              
              // Bottom Card Form
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Login Akun",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Silahkan masuk untuk melanjutkan.",
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 32),
                    _buildModernForm(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. COMPONENTS (FORM & BACKGROUND)
  // ===========================================================================

  Widget _buildModernForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel("Email atau NPSN"),
        const SizedBox(height: 8),
        TextField(
          controller: controller.npsnController,
          style: TextStyle(color: textDark, fontWeight: FontWeight.w600),
          decoration: _modernInputDecoration(
            hint: "admin@sekolah.sch.id", 
            icon: Icons.grid_view_rounded
          ),
        ),
        const SizedBox(height: 20),

        _buildInputLabel("Password"),
        const SizedBox(height: 8),
        Obx(() => TextField(
          controller: controller.passwordController,
          obscureText: controller.isObscure.value,
          style: TextStyle(color: textDark, fontWeight: FontWeight.w600),
          decoration: _modernInputDecoration(
            hint: "••••••••", 
            icon: Icons.lock_outline_rounded
          ).copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                controller.isObscure.value ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.grey[400],
                size: 20
              ),
              onPressed: () => controller.isObscure.value = !controller.isObscure.value,
            ),
          ),
        )),

        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Obx(() => SizedBox(
                  height: 20,
                  width: 20,
                  child: Checkbox(
                    value: controller.rememberMe.value,
                    activeColor: primaryBrand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                    onChanged: (val) => controller.rememberMe.value = val!,
                  ),
                )),
                const SizedBox(width: 8),
                Text("Ingat saya", style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
            TextButton(
              onPressed: () => controller.resetPassword(),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero, 
                minimumSize: const Size(0,0), 
                tapTargetSize: MaterialTapTargetSize.shrinkWrap
              ),
              child: Text("Lupa Password?", style: TextStyle(color: primaryBrand, fontWeight: FontWeight.bold, fontSize: 13)),
            )
          ],
        ),
        const SizedBox(height: 32),

        // Modern Gradient Button
        Obx(() => Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: primaryBrand.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              )
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: controller.isLoading.value 
                ? [Colors.grey.shade400, Colors.grey.shade400]
                : [primaryBrand, const Color(0xFF1976D2)] // Slightly brighter blue end
            )
          ),
          child: ElevatedButton(
            onPressed: controller.isLoading.value ? null : () => controller.login(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: controller.isLoading.value
              ? const SizedBox(
                  height: 22, 
                  width: 22, 
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                )
              : const Text("MASUK DASHBOARD", 
                  style: TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold, 
                    fontSize: 14, 
                    letterSpacing: 0.5
                  )
                ),
          ),
        )),
      ],
    );
  }

  // --- STYLING HELPERS ---

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.grey[700],
      ),
    );
  }

  InputDecoration _modernInputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14, fontWeight: FontWeight.w400),
      prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
      filled: true,
      fillColor: surfaceColor,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primaryBrand, width: 1.5),
      ),
    );
  }

  // --- LEFT BACKGROUND ART (CLEAN ABSTRACT) ---
  Widget _buildLeftBackground() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. GRADIENT BASE (No Image)
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                darkBrand,
                primaryBrand,
              ],
            ),
          ),
        ),

        // 2. ABSTRACT SHAPES (Circles & Squares)
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
        ),
        Positioned(
          top: 150,
          left: 50,
          child: Transform.rotate(
            angle: math.pi / 6,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.1), width: 4),
              ),
            ),
          ),
        ),
         Positioned(
          bottom: 200,
          right: 80,
          child: Transform.rotate(
            angle: -math.pi / 4,
            child: Container(
              width: 20,
              height: 20,
              color: accentBrand.withOpacity(0.2),
            ),
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// PAINTER: MODERN PLUS GRID (+ + +)
// ===========================================================================
class PlusGridPainter extends CustomPainter {
  final Color color;
  PlusGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double spacing = 40.0; // Jarak antar plus
    const double sizePlus = 4.0; // Ukuran plus

    for (double y = 20; y < size.height; y += spacing) {
      for (double x = 20; x < size.width; x += spacing) {
        // Gambar tanda +
        canvas.drawLine(Offset(x - sizePlus, y), Offset(x + sizePlus, y), paint);
        canvas.drawLine(Offset(x, y - sizePlus), Offset(x, y + sizePlus), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}