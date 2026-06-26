import 'package:flutter/material.dart';
import 'package:pbm_projek/widgets/catat_hasil_modal.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/production_result_model.dart';
import 'package:pbm_projek/models/waste_log_model.dart';
import 'package:pbm_projek/utils/user_helper.dart';  // ← TAMBAHKAN
import '../../widgets/bottom_nav.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  
  double _totalProduksi = 0;
  String _jenisUtama = '-';
  int _siklusAktif = 0;
  Map<String, double> _totalByJenis = {};

  List<ProductionResult> _productionResults = [];

  static const Color _primaryGreen = Color(0xFF2D6A2D);
  static const Color _bgGreen = Color(0xFFEEF7EE);
  static const Color _cardGreen = Color(0xFFE8F5E8);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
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
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

      final totalProduksi = await _firestoreService.getTotalWasteWeight(
        userId: userId,  //userId asli
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      final jenisUtama = await _firestoreService.getMostProducedJenis(
        userId: userId,  //userId asli
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      final siklusAktif = await _firestoreService.getActiveCycleCount(
        userId: userId,  //userId asli
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      final totalByJenis = await _firestoreService.getTotalProductionByJenis(
        userId: userId,  //userId asli
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      final productionResults = await _firestoreService.getProductionResults(userId);

      if (mounted) {
        setState(() {
          _totalProduksi = totalProduksi;
          _jenisUtama = jenisUtama ?? '-';
          _siklusAktif = siklusAktif;
          _totalByJenis = totalByJenis;
          _productionResults = productionResults;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('ERROR LOAD DATA: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal load data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: _primaryGreen),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Monitoring Produksi',
            style: TextStyle(
              color: _primaryGreen,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Monitoring Produksi',
          style: TextStyle(
            color: _primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: _primaryGreen),
            onPressed: () {},
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionCard(
              title: 'Ringkasan Bulan Ini',
              child: Column(
                children: [
                  _buildDataRow(
                    'Total Produksi',
                    _totalProduksi > 0 ? '${_totalProduksi.toStringAsFixed(2)} kg' : 'Belum ada data',
                    isBold: true,
                  ),
                  const Divider(color: Color(0xFFB5D5B5)),
                  _buildDataRow(
                    'Jenis Hasil Utama',
                    _jenisUtama.isNotEmpty && _jenisUtama != '-' ? _jenisUtama : 'Belum ada data',
                    isBold: true,
                  ),
                  const Divider(color: Color(0xFFB5D5B5)),
                  _buildDataRow(
                    'Siklus Aktif',
                    _siklusAktif > 0 ? '$_siklusAktif hari' : 'Belum ada',
                    isBold: true,
                  ),
                  const Divider(color: Color(0xFFB5D5B5)),
                  _buildDataRow(
                    'Periode',
                    '${DateTime.now().month}/${DateTime.now().year}',
                    isBold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Hasil',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_totalByJenis.isNotEmpty)
                    ..._totalByJenis.entries.map((entry) {
                      return Column(
                        children: [
                          _buildResultRow(
                            entry.key,
                            '${entry.value.toStringAsFixed(2)} kg',
                            '+00%',
                            true,
                          ),
                          const Divider(color: Color(0xFFB5D5B5)),
                        ],
                      );
                    }).toList()
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Belum ada data produksi',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => CatatHasilModal(
                      onSave: () {
                        _loadData();
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  '+ Catat Hasil Produksi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => _buildRiwayatProduksiModal(),
                  );
                },
                icon: const Icon(Icons.list, color: _primaryGreen),
                label: const Text(
                  'Lihat Riwayat Produksi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryGreen,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _primaryGreen, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _bgGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.eco,
                    color: _primaryGreen,
                    size: 48,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Stay Produktive and\nKeep Growing!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _primaryGreen,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: _primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value, String percentage, bool isUp) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _primaryGreen,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isUp ? const Color(0xFFD4EDD4) : const Color(0xFFFAD4D4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  isUp ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isUp ? _primaryGreen : const Color(0xFFD32F2F),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  percentage,
                  style: TextStyle(
                    fontSize: 12,
                    color: isUp ? _primaryGreen : const Color(0xFFD32F2F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayatProduksiModal() {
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
                  'Riwayat Hasil Produksi',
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
            Expanded(
              child: _productionResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada data produksi',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _productionResults.length,
                      itemBuilder: (context, index) {
                        final result = _productionResults[index];
                        return _buildRiwayatProduksiItem(result);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiwayatProduksiItem(ProductionResult result) {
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
                _formatTanggal(result.tanggal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Jenis', result.jenisHasil),
          _buildInfoRow('Jumlah', '${result.jumlah} kg'),
          _buildInfoRow('Digunakan Untuk', result.digunakanUntuk),
          _buildInfoRow('Hasil Nyata', result.hasilNyata),
          _buildInfoRow('Kualitas', result.kualitas),
          if (result.catatanDampak.isNotEmpty)
            _buildInfoRow('Catatan', result.catatanDampak),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => _buildDetailProduksiModal(result),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryGreen,
                side: const BorderSide(color: _primaryGreen),
              ),
              child: const Text('Lihat Detail Lengkap'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailProduksiModal(ProductionResult result) {
    return AlertDialog(
      title: const Text('Detail Hasil Produksi'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInfoRow('Tanggal', _formatTanggal(result.tanggal)),
            const Divider(),
            _buildInfoRow('Jenis Hasil', result.jenisHasil),
            _buildInfoRow('Jumlah', '${result.jumlah} kg'),
            _buildInfoRow('Digunakan Untuk', result.digunakanUntuk),
            _buildInfoRow('Hasil Nyata', result.hasilNyata),
            _buildInfoRow('Kualitas', result.kualitas),
            _buildInfoRow('Catatan Dampak', result.catatanDampak),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }

  String _formatTanggal(DateTime date) {
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }
}