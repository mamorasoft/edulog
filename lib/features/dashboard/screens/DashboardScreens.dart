import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  // --- STATIC DATA DUMMY ---
  final List<Map<String, dynamic>> liveClasses = [
    {
      "className": "XII-RPL 1",
      "subject": "Pemrograman Web & Perangkat Bergerak",
      "teacher": "Bpk. Wafi",
      "attendance": "95%",
      "isDone": true
    },
    {
      "className": "XI-TKJ 2",
      "subject": "Infrastruktur Jaringan",
      "teacher": "Bpk. Heru Prasetyo",
      "attendance": "100%",
      "isDone": true
    },
    {
      "className": "X-AKL 1",
      "subject": "Akuntansi Keuangan",
      "teacher": "Ibu Siti Aminah",
      "attendance": "80%",
      "isDone": false
    },
    {
      "className": "XII-RPL 2",
      "subject": "Basis Data",
      "teacher": "Bpk. Ahmad Fauzi",
      "attendance": "90%",
      "isDone": true
    },
    {
      "className": "XI-DKV 1",
      "subject": "Desain Grafis Percetakan",
      "teacher": "Ibu Rina",
      "attendance": "75%",
      "isDone": false
    },
    {
      "className": "X-MPLB 2",
      "subject": "Otomatisasi Tata Kelola",
      "teacher": "Ibu Nanda",
      "attendance": "100%",
      "isDone": true
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header & Live Indicator
            _buildHeader(),
            const SizedBox(height: 32),

            // 2. Real-time Statistics Grid (Fokus ke Mapel)
            _buildLiveStatsGrid(),
            const SizedBox(height: 32),

            // 3. Main Monitor: Live Class Monitoring (The "Control Tower")
            const Text(
              "Monitoring Kelas Berlangsung",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),
            _buildLiveClassGrid(),
            const SizedBox(height: 32),

            // 4. Two Columns Layout: Analytics & Journal/Plotting
            LayoutBuilder(builder: (context, constraints) {
              final isWide = constraints.maxWidth > 1100;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildJournalAnalytics()),
                  if (isWide) const SizedBox(width: 24),
                  if (isWide)
                    Expanded(flex: 1, child: _buildPlottingQuickView()),
                ],
              );
            }),

            if (MediaQuery.of(context).size.width <= 1100) ...[
              const SizedBox(height: 24),
              _buildPlottingQuickView(),
            ],

            const SizedBox(height: 100),
          ],
        ),
      );
    
  }

  // --- 1. HEADER DENGAN GRADIENT PREMIUM ---
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1565C0), // Warna utama EduLog
            Color(0xFF42A5F5), // Warna aksen EduLog
          ],
          begin: Alignment.topLeft,
            
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF1565C0).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Control Tower EduLog",
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2)),
              const SizedBox(height: 8),
              const Text("Selamat Pagi, Admin Wafi",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8)),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                    SizedBox(width: 8),
                    Text("Sistem Aktif: Memantau 12 Kelas Sekarang",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            ],
          ),
          const Icon(Icons.dashboard_customize_rounded,
              size: 80, color: Colors.white24),
        ],
      ),
    );
  }

  // --- 2. LIVE STATS GRID ---
  Widget _buildLiveStatsGrid() {
    return LayoutBuilder(builder: (context, constraints) {
      int crossAxisCount = constraints.maxWidth > 900 ? 4 : 2;
      return GridView.count(
        shrinkWrap: true,
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: constraints.maxWidth > 900 ? 2.0 : 1.8,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _statCard("Tingkat Hadir Jam Ini", "92%", Icons.fact_check,
              const Color(0xFF1565C0)),
          _statCard("Jurnal Terisi", "10/12", Icons.menu_book_rounded,
              Colors.orange),
          _statCard("Guru Mengajar", "12", Icons.person_search, Colors.green),
          _statCard(
              "Siswa Absen/Bolos", "8", Icons.warning_amber_rounded, Colors.red),
        ],
      );
    });
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B))),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- 3. LIVE CLASS MONITORING ---
  Widget _buildLiveClassGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 320,
        mainAxisExtent: 160,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: liveClasses.length,
      itemBuilder: (context, index) {
        final data = liveClasses[index];
        final bool isDone = data['isDone'];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isDone ? const Color(0xFF42A5F5).withOpacity(0.5) : Colors.orange.shade200,
                width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(data['className'],
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B))),
                  ),
                  Icon(isDone ? Icons.check_circle : Icons.pending,
                      color: isDone ? const Color(0xFF42A5F5) : Colors.orange,
                      size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(data['subject'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B))),
              const SizedBox(height: 4),
              Text(data['teacher'],
                  style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("${data['attendance']} Hadir",
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1565C0))),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: isDone
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(
                        isDone ? "Jurnal Selesai" : "Menunggu Jurnal",
                        style: TextStyle(
                            fontSize: 10,
                            color: isDone ? Colors.green.shade700 : Colors.orange.shade700,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // --- 4. ANALYTICS & JURNAL SECTION ---
  Widget _buildJournalAnalytics() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Statistik Penyelesaian Jurnal Mengajar",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B))),
              Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.shade100, strokeWidth: 1)),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, m) {
                        const days = [
                          'Sen',
                          'Sel',
                          'Rab',
                          'Kam',
                          'Jum',
                          'Sab'
                        ];
                        if (v.toInt() >= 0 && v.toInt() < days.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(days[v.toInt()],
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600)),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                // Data Statis untuk Chart
                barGroups: [
                  _makeBarGroup(0, 24, 20),
                  _makeBarGroup(1, 24, 22),
                  _makeBarGroup(2, 24, 24),
                  _makeBarGroup(3, 24, 18),
                  _makeBarGroup(4, 24, 21),
                  _makeBarGroup(5, 12, 12),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: Color(0xFF1565C0), label: "Target Kelas"),
              SizedBox(width: 24),
              _LegendItem(color: Color(0xFF42A5F5), label: "Jurnal Disubmit"),
            ],
          )
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
            toY: y1,
            color: const Color(0xFF1565C0),
            width: 14,
            borderRadius: BorderRadius.circular(4)),
        BarChartRodData(
            toY: y2,
            color: const Color(0xFF42A5F5),
            width: 14,
            borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  // --- 5. PLOTTING QUICK VIEW ---
  Widget _buildPlottingQuickView() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF1E293B).withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today_rounded,
                  color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text("Jadwal Mengajar (Hari Ini)",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          _plottingItem("07:00 - 08:30", "Pemrograman Web", "Bpk. Wafi", true),
          _plottingItem("08:30 - 10:00", "Infrastruktur Jaringan", "Bpk. Heru", true),
          _plottingItem("10:30 - 12:00", "B. Inggris", "Ibu Rina", false),
          _plottingItem("12:30 - 14:00", "Pendidikan Agama", "Bpk. Ustadz", false),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42A5F5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Text("Kelola Semua Plotting",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _plottingItem(
      String time, String subject, String teacher, bool isPassed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(top: 2),
            width: 85,
            child: Text(time,
                style: TextStyle(
                    color: isPassed ? Colors.white38 : Colors.white70,
                    fontSize: 11,
                    fontFamily: 'monospace')),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject,
                    style: TextStyle(
                        color: isPassed ? Colors.white38 : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const SizedBox(height: 2),
                Text(teacher,
                    style: TextStyle(
                        color: isPassed ? Colors.white24 : Colors.white54,
                        fontSize: 11)),
              ],
            ),
          ),
          if (!isPassed)
            const Padding(
              padding: EdgeInsets.only(top: 4.0),
              child: Icon(Icons.arrow_forward_ios,
                  color: Colors.white24, size: 12),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}