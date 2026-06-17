import 'package:dahsboard_admin_edulog/core/constrants/AppColors.dart';
import 'package:flutter/material.dart';

class ApprovalScreen extends StatelessWidget {
  const ApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Approval Izin & Sakit",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate800)),
                      Text("Tinjau lampiran dan berikan persetujuan.",
                          style: TextStyle(
                              color: AppColors.slate400, fontSize: 13))
                    ]),
                TextButton(
                    onPressed: () {},
                    child: const Text("Riwayat",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate500))),
              ],
            ),
            const SizedBox(height: 24),
            _buildIzinCard(
                "Dimas Anggara",
                "XI-RPL-2",
                "SAKIT",
                "07:30",
                "Hari Ini",
                "Saya demam tinggi sejak semalam Pak. Ini saya lampirkan surat dokter.",
                AppColors.red500,
                AppColors.red50,
                "surat_sakit_dimas.pdf"),
            const SizedBox(height: 16),
            _buildIzinCard(
                "Sarah Jenifer",
                "XII-AK-1",
                "IZIN KELUARGA",
                "20:00",
                "Kemarin",
                "Ada acara pernikahan kakak kandung di Bandung besok.",
                AppColors.purple500,
                AppColors.purple50,
                null),
          ],
        ),
      ),
    );
  }

  Widget _buildIzinCard(String name, String kelas, String type, String time,
      String day, String desc, Color color, Color bg, String? file) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slate200),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)
          ]),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
                width: 4,
                decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16)))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                              color: AppColors.slate50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.slate100)),
                          child: Column(children: [
                            Text(day,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.slate400)),
                            Text(time,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.slate800))
                          ]),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.slate800)),
                                  const SizedBox(width: 8),
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                          color: AppColors.slate100,
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      child: Text(kelas,
                                          style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.slate500))),
                                  const Spacer(),
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: bg,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color: color.withOpacity(0.2))),
                                      child: Text(type,
                                          style: TextStyle(
                                              color: color,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold))),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: AppColors.slate50,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: AppColors.slate100)),
                                child: Text("\"$desc\"",
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontStyle: FontStyle.italic,
                                        color: AppColors.slate600)),
                              ),
                              if (file != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      border:
                                          Border.all(color: AppColors.slate200),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Row(children: [
                                    Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                            color: AppColors.red50,
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                        child: const Icon(Icons.picture_as_pdf,
                                            color: AppColors.red500, size: 16)),
                                    const SizedBox(width: 8),
                                    Text(file,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.slate600)),
                                    const Spacer(),
                                    const Icon(Icons.visibility,
                                        size: 16, color: AppColors.blue500)
                                  ]),
                                )
                              ]
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Spacer(),
                        ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.close,
                                color: AppColors.slate600, size: 16),
                            label: const Text("Reject",
                                style: TextStyle(color: AppColors.slate600)),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                side:
                                    const BorderSide(color: AppColors.slate200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)))),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.check,
                                color: Colors.white, size: 16),
                            label: const Text("Approve",
                                style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.blue600,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)))),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
