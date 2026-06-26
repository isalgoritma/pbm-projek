import 'package:flutter/material.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/waste_log_model.dart';
import 'package:pbm_projek/utils/user_helper.dart'; // ✅ TAMBAHKAN INI
import 'estimasi_dialog.dart';

class RiwayatModal extends StatefulWidget {
  const RiwayatModal({super.key});

  @override
  State<RiwayatModal> createState() => _RiwayatModalState();
}

class _RiwayatModalState extends State<RiwayatModal> {
  final FirestoreService _firestoreService = FirestoreService();
  List<WasteLog> _wasteLogs = [];
  bool _isLoading = true;
  String _filterPeriod = 'Hari Ini';

  static const Color _primaryGreen = Color(0xFF2D6A2D);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // ✅ PERBAIKAN: Ganti 'user123' dengan UserHelper.userId
      final userId = UserHelper.userId;
      
      if (userId == null) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User belum login'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final now = DateTime.now();
      DateTime startDate;
      DateTime endDate;

      if (_filterPeriod == 'Hari Ini') {
        startDate = DateTime(now.year, now.month, now.day);
        endDate = startDate.add(const Duration(days: 1));
      } else if (_filterPeriod == 'Minggu Ini') {
        startDate = now.subtract(Duration(days: now.weekday - 1));
        startDate = DateTime(startDate.year, startDate.month, startDate.day);
        endDate = startDate.add(const Duration(days: 7));
      } else {
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 1);
      }

      final logs = await _firestoreService.getWasteLogsByDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      );

      if (mounted) {
        setState(() {
          _wasteLogs = logs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal load data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatTanggal(DateTime date) {
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Input Limbah',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _primaryGreen,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildFilterSection(),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
                  : _wasteLogs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Belum ada data untuk periode ini',
                                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Silakan input limbah terlebih dahulu',
                                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _wasteLogs.length,
                          itemBuilder: (context, index) {
                            return _buildRiwayatItem(context, _wasteLogs[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Row(
      children: [
        Expanded(child: _buildFilterButton('Hari Ini')),
        const SizedBox(width: 8),
        Expanded(child: _buildFilterButton('Minggu Ini')),
        const SizedBox(width: 8),
        Expanded(child: _buildFilterButton('Bulan Ini')),
      ],
    );
  }

  Widget _buildFilterButton(String period) {
    final isActive = _filterPeriod == period;
    return OutlinedButton(
      onPressed: () {
        if (_filterPeriod != period) {
          setState(() {
            _filterPeriod = period;
          });
          _loadData();
        }
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: isActive ? Colors.white : _primaryGreen,
        backgroundColor: isActive ? _primaryGreen : Colors.white,
        side: const BorderSide(color: _primaryGreen),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Text(period, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildRiwayatItem(BuildContext context, WasteLog log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFB5D5B5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: _primaryGreen, size: 18),
              const SizedBox(width: 8),
              Text(
                _formatTanggal(log.tanggal),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Jenis: ${log.jenisSampah.join(", ")}'),
          Text('Berat: ${log.berat} kg'),
          Text('Kondisi: ${log.kondisi}'),
          if (log.catatan.isNotEmpty) Text('Catatan: ${log.catatan}'),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => EstimasiDialog(
                    tanggal: log.tanggal,
                    jenisList: log.jenisSampah,
                    berat: log.berat,
                    estimasi: EstimasiPemanfaatan(
                      kompos: log.estimasi['kompos'] ?? 0,
                      pakanTernak: log.estimasi['pakanTernak'] ?? 0,
                      pupukOrganik: log.estimasi['pupukOrganik'] ?? 0,
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryGreen,
                side: const BorderSide(color: _primaryGreen),
              ),
              child: const Text('Lihat Detail Estimasi'),
            ),
          ),
        ],
      ),
    );
  }
}