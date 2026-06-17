import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String _selectedFilter = 'Semua'; // 'Semua', 'Unread', 'High'

  // Mock Data Pesan Masuk
  final List<Map<String, dynamic>> _messages = [
    {
      "id": 1,
      "sender": "Rendi Saputra",
      "role": "Siswa - XII RPL 1",
      "type": "security", // security, system, info
      "title": "Lupa Password Akun",
      "message": "Pak, saya lupa password login aplikasi. Mohon dibantu reset password saya.",
      "time": "5 menit yang lalu",
      "isRead": false,
      "isHighPriority": true,
    },
    {
      "id": 2,
      "sender": "Sistem EduLog",
      "role": "System Notification",
      "type": "system",
      "title": "Rekap Absensi Harian Siap",
      "message": "Laporan absensi untuk tanggal 12 Maret 2026 sudah digenerate. Silakan unduh.",
      "time": "1 jam yang lalu",
      "isRead": false,
      "isHighPriority": false,
    },
    {
      "id": 3,
      "sender": "Siti Aminah",
      "role": "Siswa - X AK 2",
      "type": "info",
      "title": "Konfirmasi Data NISN",
      "message": "Data NISN saya di aplikasi sepertinya salah ketik pak, seharusnya belakangnya 88.",
      "time": "Kemarin, 14:30",
      "isRead": true,
      "isHighPriority": false,
    },
    {
      "id": 4,
      "sender": "Budi Santoso",
      "role": "Guru - Matematika",
      "type": "info",
      "title": "Izin tidak masuk besok",
      "message": "Besok saya ada dinas luar ke Dinas Pendidikan, mohon izin tidak finger print.",
      "time": "Kemarin, 09:15",
      "isRead": true,
      "isHighPriority": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filter logic sederhana
    List<Map<String, dynamic>> displayedMessages = _messages;
    if (_selectedFilter == 'Unread') {
      displayedMessages = _messages.where((m) => m['isRead'] == false).toList();
    } else if (_selectedFilter == 'High') {
      displayedMessages = _messages.where((m) => m['isHighPriority'] == true).toList();
    }

    return Container(
      height: MediaQuery.of(context).size.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HEADER SECTION ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Inbox & Notifikasi", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.slate800)),
                  SizedBox(height: 4),
                  Text("Pusat pesan masuk, permohonan reset password, dan notifikasi sistem.", style: TextStyle(fontSize: 14, color: AppColors.slate500)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    for (var m in _messages) {
                      m['isRead'] = true;
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Semua pesan ditandai sudah dibaca")));
                },
                icon: const Icon(Icons.done_all, size: 16, color: AppColors.slate600),
                label: const Text("Tandai Semua Dibaca", style: TextStyle(color: AppColors.slate600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.slate200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              )
            ],
          ),
          const SizedBox(height: 24),
      
          // --- FILTER TABS ---
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFilterTab("Semua Pesan", 'Semua'),
                _buildFilterTab("Belum Dibaca", 'Unread', count: _messages.where((m) => m['isRead'] == false).length),
                _buildFilterTab("Penting", 'High', count: _messages.where((m) => m['isHighPriority'] == true).length),
              ],
            ),
          ),
          const SizedBox(height: 24),
      
          // --- MESSAGE LIST ---
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
                boxShadow: [
                  BoxShadow(color: AppColors.slate900.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: displayedMessages.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox_outlined, size: 64, color: AppColors.slate300),
                          const SizedBox(height: 16),
                          Text("Tidak ada pesan di folder ini", style: TextStyle(color: AppColors.slate400)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(0),
                      itemCount: displayedMessages.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.slate100),
                      itemBuilder: (context, index) {
                        return _buildMessageItem(displayedMessages[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildFilterTab(String label, String value, {int count = 0}) {
    bool isActive = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : null,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isActive ? AppColors.slate800 : AppColors.slate500,
                fontSize: 13,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.blue100 : AppColors.slate200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppColors.blue600 : AppColors.slate600,
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildMessageItem(Map<String, dynamic> msg) {
    bool isRead = msg['isRead'];
    
    // Icon Logic
    IconData iconData = Icons.notifications;
    Color iconColor = AppColors.blue500;
    Color iconBg = AppColors.blue50;

    if (msg['type'] == 'security') {
      iconData = Icons.lock_reset;
      iconColor = AppColors.red500;
      iconBg = AppColors.red50;
    } else if (msg['type'] == 'system') {
      iconData = Icons.dns;
      iconColor = AppColors.purple500;
      iconBg = AppColors.purple50;
    }

    return Material(
      color: isRead ? Colors.white : AppColors.blue50.withOpacity(0.3),
      child: InkWell(
        onTap: () {
          // Buka Detail Pesan (Nanti bisa pake Dialog)
          setState(() {
            msg['isRead'] = true;
          });
          _showDetailDialog(msg);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Icon
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: iconColor.withOpacity(0.1)),
                ),
                child: Icon(iconData, color: iconColor),
              ),
              const SizedBox(width: 16),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(msg['sender'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isRead ? AppColors.slate700 : AppColors.slate900)),
                        Text(msg['time'], style: TextStyle(fontSize: 11, color: isRead ? AppColors.slate400 : AppColors.blue600, fontWeight: isRead ? FontWeight.normal : FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(msg['role'], style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
                    const SizedBox(height: 8),
                    Text(msg['title'], style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isRead ? AppColors.slate600 : AppColors.slate800)),
                    const SizedBox(height: 4),
                    Text(
                      msg['message'], 
                      maxLines: 2, 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: AppColors.slate500),
                    ),
                    
                    // Quick Action Button (Khusus Reset Password)
                    if (msg['type'] == 'security' && !isRead) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Simulasi Reset
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Password ${msg['sender']} berhasil direset ke default!")));
                            setState(() => msg['isRead'] = true);
                          },
                          icon: const Icon(Icons.key, size: 14, color: Colors.white),
                          label: const Text("Reset Password Sekarang", style: TextStyle(fontSize: 11, color: Colors.white)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.red500, elevation: 0),
                        ),
                      )
                    ]
                  ],
                ),
              ),

              // Unread Dot
              if (!isRead)
                Container(
                  margin: const EdgeInsets.only(left: 12, top: 20),
                  width: 10, height: 10,
                  decoration: const BoxDecoration(color: AppColors.blue600, shape: BoxShape.circle),
                )
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> msg) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(backgroundColor: AppColors.slate100, child: Icon(Icons.person, color: AppColors.slate500)),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(msg['sender'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(msg['role'], style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
                  ]),
                  const Spacer(),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))
                ],
              ),
              const Divider(height: 32),
              Text(msg['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(msg['message'], style: const TextStyle(color: AppColors.slate600, height: 1.5)),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup")),
                  const SizedBox(width: 12),
                  if (msg['type'] == 'security')
                    ElevatedButton(onPressed: (){ Navigator.pop(context); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.red500), child: const Text("Reset Password", style: TextStyle(color: Colors.white))),
                  if (msg['type'] != 'security')
                    ElevatedButton(onPressed: (){ Navigator.pop(context); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.blue600), child: const Text("Balas Pesan", style: TextStyle(color: Colors.white))),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}