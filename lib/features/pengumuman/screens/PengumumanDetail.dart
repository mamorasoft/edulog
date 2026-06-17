import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';

class PengumumanDetail extends StatefulWidget {
  const PengumumanDetail({super.key});

  @override
  State<PengumumanDetail> createState() => _PengumumanDetailState();
}

class _PengumumanDetailState extends State<PengumumanDetail> {
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _filterCategories = [
    "Semua",
    "Informasi",
    "Akademik",
    "Kegiatan",
    "Darurat",
    "Prestasi"
  ];

  // Mock Data Lengkap
  final List<Map<String, dynamic>> _allHistory = [
    {
      "title": "Libur Awal Ramadhan 1447H",
      "category": "Informasi",
      "target": "Semua Siswa",
      "date": "12 Mar 2026, 08:00",
      "content":
          "Diberitahukan kepada seluruh siswa bahwa kegiatan belajar mengajar diliburkan mulai tanggal 13-15 Maret 2026 dalam rangka awal puasa.",
      "sentBy": "Admin Sekolah",
      "attachment": "surat_edaran.pdf"
    },
    {
      "title": "Jadwal Ujian Praktek Kejuruan",
      "category": "Akademik",
      "target": "XII-RPL",
      "date": "10 Mar 2026, 09:30",
      "content":
          "Persiapkan laptop dan tools coding kalian untuk ujian praktek minggu depan. Jadwal detail terlampir.",
      "sentBy": "Kaprog RPL",
      "attachment": "jadwal_ukk.pdf"
    },
    {
      "title": "Dokumentasi Porseni",
      "category": "Kegiatan",
      "target": "Semua Siswa",
      "date": "08 Mar 2026, 14:00",
      "content":
          "Foto-foto kegiatan Porseni minggu lalu sudah bisa diakses di server sekolah.",
      "sentBy": "OSIS",
      "attachment": "porseni_2026.jpg"
    },
    {
      "title": "Peringatan Kedisiplinan",
      "category": "Darurat",
      "target": "X-TKJ",
      "date": "05 Mar 2026, 07:15",
      "content":
          "Ditemukan banyak siswa terlambat di kelas X-TKJ. Harap wali kelas segera menindaklanjuti.",
      "sentBy": "Kesiswaan",
      "attachment": null
    },
    {
      "title": "Juara 1 LKS Provinsi",
      "category": "Prestasi",
      "target": "Semua Siswa",
      "date": "01 Mar 2026, 10:00",
      "content":
          "Selamat kepada Budi Santoso (XII-RPL) atas pencapaian Medali Emas di LKS Web Tech tingkat Provinsi.",
      "sentBy": "Humas",
      "attachment": "foto_juara.jpg"
    },
    {
      "title": "Maintenance Server CBT",
      "category": "Informasi",
      "target": "Semua Siswa",
      "date": "28 Feb 2026, 16:00",
      "content":
          "Server ujian akan dimatikan sementara untuk pemeliharaan pada hari Sabtu jam 18:00 - 21:00 WIB.",
      "sentBy": "Tim IT",
      "attachment": null
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filter Logic
    final filteredList = _allHistory.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item['category'] == _selectedCategory;
      final matchesSearch = item['title']
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          item['content'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50 equivalent
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.slate800),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Riwayat Pengumuman",
            style: TextStyle(
                color: AppColors.slate800,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: AppColors.slate200, height: 1.0),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.filter_list_rounded,
                color: AppColors.slate600),
            tooltip: "Filter Lanjutan",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // --- SEARCH & FILTER SECTION ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            child: Column(
              children: [
                // Search Bar with Premium Look
                Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.slate900.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4))
                      ]),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: "Cari berdasarkan judul atau isi pesan...",
                      hintStyle: const TextStyle(
                          color: AppColors.slate400, fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.blue600),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.slate200)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.slate200)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.blue500)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: _filterCategories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          child: FilterChip(
                            label: Text(cat),
                            labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.slate600,
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500),
                            selected: isSelected,
                            checkmarkColor: Colors.white,
                            selectedColor: AppColors.blue600,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                                color: isSelected
                                    ? AppColors.blue600
                                    : AppColors.slate200),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            onSelected: (val) =>
                                setState(() => _selectedCategory = cat),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.slate200),

          // --- LIST CONTENT ---
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.search_off_rounded,
                              size: 48, color: AppColors.slate400),
                        ),
                        const SizedBox(height: 16),
                        const Text("Tidak ada pengumuman ditemukan",
                            style: TextStyle(
                                color: AppColors.slate500,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text("Coba ubah kata kunci pencarian atau filter",
                            style: TextStyle(
                                color: AppColors.slate400, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: filteredList.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _buildHistoryCard(filteredList[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    // Badge Styles Logic
    Color badgeColor;
    Color badgeBg;
    IconData categoryIcon;

    switch (item['category']) {
      case 'Darurat':
        badgeColor = AppColors.red600;
        badgeBg = AppColors.red50;
        categoryIcon = Icons.warning_rounded;
        break;
      case 'Akademik':
        badgeColor = AppColors.blue600;
        badgeBg = AppColors.blue50;
        categoryIcon = Icons.school_rounded;
        break;
      case 'Kegiatan':
        badgeColor = AppColors.purple600;
        badgeBg = AppColors.purple50;
        categoryIcon = Icons.event_rounded;
        break;
      case 'Prestasi':
        badgeColor = AppColors.orange500;
        badgeBg = AppColors.orange50;
        categoryIcon = Icons.emoji_events_rounded;
        break;
      default:
        badgeColor = AppColors.green600;
        badgeBg = AppColors.green50;
        categoryIcon = Icons.info_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
              color: AppColors.slate900.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.slate50))),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: badgeBg, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      Icon(categoryIcon, size: 14, color: badgeColor),
                      const SizedBox(width: 6),
                      Text(item['category'],
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: badgeColor)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text("•  Target: ${item['target']}",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                          fontWeight: FontWeight.w500)),
                ),
                Text(item['date'].split(',')[0],
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // Body Card
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['title'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.slate800,
                        height: 1.3)),
                const SizedBox(height: 10),
                Text(item['content'],
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.slate600, height: 1.6)),

                // Attachment Section
                if (item['attachment'] != null)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slate200)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.attach_file_rounded,
                              size: 16, color: AppColors.blue600),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['attachment'],
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.slate800,
                                      fontWeight: FontWeight.w600)),
                              const Text("Klik untuk mengunduh",
                                  style: TextStyle(
                                      fontSize: 10, color: AppColors.slate400))
                            ],
                          ),
                        ),
                        const Icon(Icons.download_rounded,
                            size: 20, color: AppColors.slate400),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Footer Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC), // Slate 50
                border: Border(top: BorderSide(color: AppColors.slate100))),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.white,
                  child:
                      Icon(Icons.person, size: 14, color: AppColors.slate500),
                ),
                const SizedBox(width: 8),
                RichText(
                    text: TextSpan(
                        text: "Dikirim oleh: ",
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.slate500),
                        children: [
                      TextSpan(
                          text: item['sentBy'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate700))
                    ])),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppColors.green50,
                      borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    children: const [
                      Icon(Icons.check_circle_rounded,
                          size: 14, color: AppColors.green600),
                      SizedBox(width: 4),
                      Text("Terkirim",
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.green600,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
