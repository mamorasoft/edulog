import 'package:dahsboard_admin_edulog/GlobalsFunctions.dart';
import 'package:dahsboard_admin_edulog/controller/AuthController.dart';
import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:dahsboard_admin_edulog/features/attendance/screens/AttendanceScreen.dart';
import 'package:dahsboard_admin_edulog/features/classes/ClassesScreen.dart';
import 'package:dahsboard_admin_edulog/features/dashboard/screens/DashboardScreens.dart';
import 'package:dahsboard_admin_edulog/features/dashboard/screens/LoginScreen.dart';
import 'package:dahsboard_admin_edulog/features/inbox/screens/InboxScreen.dart';
import 'package:dahsboard_admin_edulog/features/manajemen%20akademik/AcademicYearsScreen.dart';
import 'package:dahsboard_admin_edulog/features/manajemen%20akademik/ScheduleScreen.dart';
import 'package:dahsboard_admin_edulog/features/manajemen%20akademik/SubjectScreen.dart';
import 'package:dahsboard_admin_edulog/features/manajemen%20akademik/TeachingJournalScreen.dart';
import 'package:dahsboard_admin_edulog/features/pengumuman/screens/PengumumanScreen.dart';
import 'package:dahsboard_admin_edulog/features/qrgenerator/screens/QrGeneratorScreen.dart';
import 'package:dahsboard_admin_edulog/features/school_profile/screens/SchoolProfileScreen.dart';
import 'package:dahsboard_admin_edulog/features/students/screens/StudentsListScreen.dart';
import 'package:dahsboard_admin_edulog/features/teacher/screens/TeacherScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  bool _sidebarOpen = true;
  String _currentTab = 'dashboard';

  final auth = Get.put(AuthController());

  // Brand Colors (Disamakan dengan Login)
  final Color primaryBlue = const Color(0xFF1565C0);
  final Color deepBlue = const Color(0xFF0D47A1);
  final Color bgContent = const Color(0xFFF1F5F9); // Slate 100

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 1024;
    final sidebarWidth = _sidebarOpen ? 280.0 : 80.0;

    return Scaffold(
      backgroundColor: bgContent,
      body: Row(
        children: [
          // 1. SIDEBAR (PREMIUM GRADIENT WITH GEOMETRIC PATTERNS)
          if (isDesktop)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: sidebarWidth,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [deepBlue, primaryBlue],
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(2, 0))
                  ]),
              child: ClipRect(
                // Mencegah corak keluar dari container
                child: Stack(
                  children: [
                    // --- CORAK GEOMETRIS ---
                    Positioned(
                      top: -80,
                      right: -80,
                      child: Container(
                        width: 200,
                        height: 200,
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
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 120,
                      left: -20,
                      child: Transform.rotate(
                        angle: 0.2,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                                width: 2),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 180,
                      right: -20,
                      child: Transform.rotate(
                        angle: -0.2,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                                width: 2),
                          ),
                        ),
                      ),
                    ),

                    // --- KONTEN UTAMA SIDEBAR ---
                    _buildSidebarContent(),
                  ],
                ),
              ),
            ),

          // 2. MAIN CONTENT AREA
          Expanded(
            child: Column(
              children: [
                // HEADER (Floating Style)
                _buildHeader(isDesktop),

                // BODY CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Breadcrumbs / Title Section
                        // if (_currentTab != 'dashboard')
                        //   Padding(
                        //     padding: const EdgeInsets.only(bottom: 24),
                        //     child: Row(
                        //       children: [
                        //         Container(
                        //           padding: const EdgeInsets.symmetric(
                        //               horizontal: 12, vertical: 6),
                        //           decoration: BoxDecoration(
                        //               color: Colors.white,
                        //               borderRadius: BorderRadius.circular(20),
                        //               border: Border.all(
                        //                   color: AppColors.slate200)),
                        //           child: Row(
                        //             children: [
                        //               const Icon(Icons.home_outlined,
                        //                   size: 14, color: AppColors.slate500),
                        //               const SizedBox(width: 8),
                        //               Text("/ ${_getTabTitle()}",
                        //                   style: const TextStyle(
                        //                       fontSize: 12,
                        //                       color: AppColors.slate500)),
                        //             ],
                        //           ),
                        //         )
                        //       ],
                        //     ),
                        //   ),

                        // The Actual Page
                        _buildBodyContent(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      // Mobile Drawer
      drawer: !isDesktop
          ? Drawer(
              width: 280,
              child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [deepBlue, primaryBlue]),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -100,
                        right: -100,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.05)),
                        ),
                      ),
                      Positioned(
                        bottom: -50,
                        left: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.05)),
                        ),
                      ),
                      _buildSidebarContent()
                    ],
                  )),
            )
          : null,
    );
  }

  // --- CONTENT SWITCHER ---
  Widget _buildBodyContent() {
    switch (_currentTab) {
      case 'dashboard':
        return DashboardScreen();
      case 'profil':
        return const SchoolProfileScreen();
      case 'siswa':
        return StudentListScreen();
      case 'teacher':
        return TeacherListScreen();
      case 'classes':
        return ClassesScreen();
      case 'inbox':
        return const InboxScreen();
      case 'info':
        return PengumumanScreen();
      case 'qr':
        return QrGeneratorScreen();

      // --- MENU LAMA DIREVISI MENJADI MENU BARU ---
      case 'rekap': // Ini masih screen lama (bisa dipakai untuk rekap bulanan)
        return const AttendanceRecapScreen();

      // --- PLACEHOLDER MENU BARU EDULOG V1.1.0 ---
      case 'academic_year':
        return AcademicYearScreen();
      case 'subjects':
        return SubjectsScreen();
      case 'schedules':
        return SchedulesScreen();
      case 'jurnal':
        return TeachingJournalScreen();

      default:
        return Center(
            child: Text("Halaman '$_currentTab' sedang dalam pengembangan."));
    }
  }

  String _getTabTitle() {
    switch (_currentTab) {
      case 'profil':
        return "Profil Sekolah";
      case 'siswa':
        return "Master Data Siswa";
      case 'teacher':
        return "Master Data Guru";
      case 'classes':
        return "Master Data Kelas";
      case 'inbox':
        return "Kotak Masuk & Notifikasi";
      case 'info':
        return "Pengumuman";
      case 'qr':
        return "QR Code Generator";

      // --- TITLE BARU ---
      case 'academic_year':
        return "Tahun Ajaran";
      case 'subjects':
        return "Mata Pelajaran";
      case 'schedules':
        return "Plotting Jadwal";
      case 'jurnal':
        return "Jurnal Mengajar";
      case 'rekap':
        return "Laporan Absensi";

      default:
        return "Dashboard";
    }
  }

  // --- SIDEBAR WIDGETS ---
  Widget _buildSidebarContent() {
    return Column(
      children: [
        // Brand Area
     Container(
  height: 80,
  padding: const EdgeInsets.symmetric(horizontal: 20),
  alignment: Alignment.centerLeft,
  child: Row(
    mainAxisAlignment: _sidebarOpen
        ? MainAxisAlignment.start
        : MainAxisAlignment.center,
    children: [
      // BOX LOGO BULAT
      Container(
        width: 60, // Ukuran sedikit diperbesar agar tidak kekecilan
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle, // Pakai lingkaran
          color: Colors.white, // Background putih bersih biar tidak ada hitam-hitam
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval( // Pakai ClipOval agar gambar pasti bulat
          child: auth.schoolLogo.value != null && auth.schoolLogo.value!.isNotEmpty
              ? Image.network(
                  GlobalsFunctions.getImageUrl(auth.schoolLogo.value!),
                  fit: BoxFit.cover, // Cover agar penuh menutupi lingkaran
                  errorBuilder: (context, error, stackTrace) => 
                      const Icon(Icons.school, color: Color(0xFF1565C0), size: 28),
                )
              : Image.asset(
                  "assets/images/logolauncherfix.png",
                  fit: BoxFit.cover,
                ),
        ),
      ),
      
      // TEXT HEADER
      if (_sidebarOpen) ...[
        const SizedBox(width: 15),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "EduLog",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              "Admin Console",
              style: TextStyle(
                color: Colors.white70, 
                fontSize: 11,
              ),
            ),
          ],
        ),
      ]
    ],
  ),
)
,

        // Navigation List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            children: [
              _buildNavGroup("DASHBOARD"),
              _buildNavItem(Icons.dashboard_rounded, "Dashboard", 'dashboard'),

              // --- KELOMPOK BARU: DATA MASTER ---
              _buildNavGroup("DATA MASTER"),
              _buildNavItem(Icons.people_alt_outlined, "Data Siswa", 'siswa'),
              _buildNavItem(
                  Icons.supervisor_account_outlined, "Data Guru", 'teacher'),
              _buildNavItem(Icons.class_, "Data Kelas", 'classes'),

              // --- KELOMPOK BARU: MANAJEMEN AKADEMIK (v1.1.0) ---
              _buildNavGroup("MANAJEMEN AKADEMIK"),
              _buildNavItem(Icons.calendar_today_rounded, "Tahun Ajaran",
                  'academic_year'),
              _buildNavItem(
                  Icons.menu_book_rounded, "Mata Pelajaran", 'subjects'),
              _buildNavItem(
                  Icons.edit_calendar_rounded, "Plotting Jadwal", 'schedules'),

              // --- KELOMPOK BARU: MONITORING & REKAP (v1.1.0) ---
              _buildNavGroup("MONITORING & REKAP"),
              _buildNavItem(
                  Icons.assignment_ind_outlined, "Jurnal Mengajar", 'jurnal'),
              _buildNavItem(
                  Icons.bar_chart_rounded, "Laporan Absensi", 'rekap'),

              // --- KELOMPOK BARU: ADMINISTRASI ---
              _buildNavGroup("ADMINISTRASI"),
              _buildNavItem(Icons.domain, "Profil Sekolah", 'profil'),
              _buildNavItem(Icons.qr_code_2_rounded, "QR Generator", 'qr'),
              _buildNavItem(Icons.campaign_outlined, "Pengumuman", 'info'),
              _buildNavItem(Icons.notifications_none_rounded, "Inbox", 'inbox'),
            ],
          ),
        ),

        // Footer User Profile (Sidebar Bottom)
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1))),
          child: Row(
            mainAxisAlignment: _sidebarOpen
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Text("AD",
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
              if (_sidebarOpen) ...[
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Administrator",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                      Text("admin@sekolah.id",
                          style:
                              TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
                InkWell(
                    onTap: () => _showLogoutDialog(context),
                    child: const Icon(Icons.logout_rounded,
                        color: Colors.white70, size: 20)),
              ]
            ],
          ),
        )
      ],
    );
  }

  Widget _buildNavGroup(String label) {
    if (!_sidebarOpen) return const SizedBox(height: 16);
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 24, bottom: 8),
      child: Text(label,
          style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0)),
    );
  }

  Widget _buildNavItem(IconData icon, String label, String id,
      {int badge = 0}) {
    final isActive = _currentTab == id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _currentTab = id),
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.white.withOpacity(0.1),
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.1), blurRadius: 10)
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: _sidebarOpen
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 22,
                  color:
                      isActive ? primaryBlue : Colors.white.withOpacity(0.7)),
              if (_sidebarOpen) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                        color: isActive
                            ? primaryBlue
                            : Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.normal),
                  ),
                ),
                if (badge > 0)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: AppColors.red500, shape: BoxShape.circle),
                    child: Text(badge.toString(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  )
              ]
            ],
          ),
        ),
      ),
    );
  }

  // --- HEADER WIDGET (RE-DESIGNED) ---
  Widget _buildHeader(bool isDesktop) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              if (isDesktop) {
                setState(() => _sidebarOpen = !_sidebarOpen);
              } else {
                Scaffold.of(context).openDrawer();
              }
            },
            icon: const Icon(Icons.menu_rounded, color: AppColors.slate600),
            splashRadius: 24,
          ),
          const SizedBox(width: 16),
          if (isDesktop)
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hai, Admin Sekolah 👋",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate800)),
                Text("Semoga harimu menyenangkan!",
                    style: TextStyle(fontSize: 12, color: AppColors.slate400)),
              ],
            ),
          const Spacer(),
          if (isDesktop)
            Container(
              width: 300,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AppColors.slate400),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Cari menu atau data...",
                        hintStyle:
                            TextStyle(color: AppColors.slate400, fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 24),
          _buildHeaderIcon(Icons.notifications_none_rounded, hasBadge: true),
          const SizedBox(width: 12),
          _buildHeaderIcon(Icons.help_outline_rounded),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            offset: const Offset(0, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            shadowColor: Colors.black.withOpacity(0.2),
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              } else if (value == 'profile') {
                setState(() => _currentTab = 'profil');
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Admin Sekolah",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate800)),
                    Text("admin@sekolah.sch.id",
                        style:
                            TextStyle(fontSize: 12, color: AppColors.slate500)),
                    Divider(color: AppColors.slate100, height: 20),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded,
                        color: AppColors.slate600, size: 20),
                    SizedBox(width: 12),
                    Text("Edit Profil",
                        style: TextStyle(color: AppColors.slate700)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined,
                        color: AppColors.slate600, size: 20),
                    SizedBox(width: 12),
                    Text("Pengaturan",
                        style: TextStyle(color: AppColors.slate700)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded,
                        color: AppColors.red500, size: 20),
                    SizedBox(width: 12),
                    Text("Keluar Akun",
                        style: TextStyle(
                            color: AppColors.red500,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.blue100, width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.blue600.withOpacity(0.1),
                        blurRadius: 8)
                  ]),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.blue50,
                child: Icon(Icons.person, size: 20, color: AppColors.blue600),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon, {bool hasBadge = false}) {
    return Stack(
      children: [
        IconButton(
          onPressed: () {},
          icon: Icon(icon, color: AppColors.slate500),
          splashRadius: 24,
        ),
        if (hasBadge)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                  color: AppColors.red500,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5)),
            ),
          )
      ],
    );
  }

  // --- LOGOUT CONFIRMATION DIALOG ---
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: AppColors.red50,
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.logout_rounded, color: AppColors.red500),
            ),
            const SizedBox(width: 12),
            const Text("Keluar Sesi?",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate800)),
          ],
        ),
        content: const Text(
          "Anda harus login kembali untuk mengakses dashboard admin. Pastikan pekerjaan Anda sudah tersimpan.",
          style: TextStyle(color: AppColors.slate500, height: 1.5),
        ),
        actionsPadding: const EdgeInsets.all(20),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal",
                style: TextStyle(
                    color: AppColors.slate500, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red600,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () async {
              Get.find<AuthController>().logout();
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (context) => LoginScreen()));
            },
            child: const Text("Ya, Keluar",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
