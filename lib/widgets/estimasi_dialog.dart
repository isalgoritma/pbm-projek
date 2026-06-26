import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EstimasiPemanfaatan {
  final double kompos;
  final double pakanTernak;
  final double pupukOrganik;

  EstimasiPemanfaatan({
    required this.kompos,
    required this.pakanTernak,
    required this.pupukOrganik,
  });

  factory EstimasiPemanfaatan.hitung({
    required double berat,
    required List<String> jenisList,
    required String kondisi,
  }) {
    double faktorKompos = 0.3;
    double faktorPakan = 0.5;
    double faktorPupuk = 0.2;
    
    if (jenisList.contains('Sisa Sayuran')) {
      faktorKompos = 0.45;
      faktorPakan = 0.35;
      faktorPupuk = 0.20;
    } else if (jenisList.contains('Sisa Buah')) {
      faktorKompos = 0.30;
      faktorPakan = 0.50;
      faktorPupuk = 0.20;
    } else if (jenisList.contains('Sisa Makanan')) {
      faktorKompos = 0.40;
      faktorPakan = 0.40;
      faktorPupuk = 0.20;
    }
    
    if (kondisi == 'Kering') {
      berat = berat * 0.7;
    }

    return EstimasiPemanfaatan(
      kompos: double.parse((berat * faktorKompos).toStringAsFixed(2)),
      pakanTernak: double.parse((berat * faktorPakan).toStringAsFixed(2)),
      pupukOrganik: double.parse((berat * faktorPupuk).toStringAsFixed(2)),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'kompos': kompos,
      'pakan_ternak': pakanTernak,
      'pupuk_organik': pupukOrganik,
    };
  }

  factory EstimasiPemanfaatan.fromMap(Map<String, dynamic> map) {
    return EstimasiPemanfaatan(
      kompos: map['kompos']?.toDouble() ?? 0.0,
      pakanTernak: map['pakan_ternak']?.toDouble() ?? 0.0,
      pupukOrganik: map['pupuk_organik']?.toDouble() ?? 0.0,
    );
  }
}

class EstimasiDialog extends StatelessWidget {
  final DateTime tanggal;
  final List<String> jenisList;
  final double berat;
  final EstimasiPemanfaatan estimasi;

  const EstimasiDialog({
    super.key,
    required this.tanggal,
    required this.jenisList,
    required this.berat,
    required this.estimasi,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Estimasi Pemanfaatan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D6A2D),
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFD4EDD4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2D6A2D)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2D6A2D),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Limbah berhasil dicatat!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D6A2D),
                          ),
                        ),
                        Text(
                          'Berikut estimasi pemanfaatan dari limbah yang Anda masukkan.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF2D6A2D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildRingkasanInput(),
            const SizedBox(height: 16),
            const Text(
              'Estimasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D6A2D),
              ),
            ),
            const SizedBox(height: 12),
            _buildEstimasiItem('Kompos', '${estimasi.kompos} kg'),
            _buildEstimasiItem('Pakan Ternak', '${estimasi.pakanTernak} porsi'),
            _buildEstimasiItem('Pupuk Organik', '${estimasi.pupukOrganik} kg'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D6A2D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Selesai',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasanInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFB5D5B5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: const Color(0xFF2D6A2D),
                size: 24,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tanggal',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    DateFormat('dd MMMM yyyy').format(tanggal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const VerticalDivider(width: 20, color: Color(0xFFB5D5B5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jenis',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  jenisList.join(', '),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimasiItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFFB5D5B5), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D6A2D),
            ),
          ),
        ],
      ),
    );
  }
}
