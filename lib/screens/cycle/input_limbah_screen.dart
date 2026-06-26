import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pbm_projek/utils/user_helper.dart';
import 'package:pbm_projek/widgets/bottom_nav.dart';
import 'package:pbm_projek/widgets/estimasi_dialog.dart';
import 'package:pbm_projek/widgets/riwayat_modal.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/waste_log_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:pbm_projek/utils/user_helper.dart';

class InputLimbahScreen extends StatefulWidget {
  const InputLimbahScreen({super.key});

  @override
  State<InputLimbahScreen> createState() => _InputLimbahScreenState();
}

class _InputLimbahScreenState extends State<InputLimbahScreen> {
  DateTime _selectedDate = DateTime.now();
  final List<File> _fotoFiles = [];
  final ImagePicker _picker = ImagePicker();
  final FirestoreService _firestoreService = FirestoreService();
  
  final Map<String, bool> _jenisSampah = {
    'Sisa Sayuran': false,
    'Sisa Buah': false,
    'Sisa Makanan': false,
    'Daun Kering': false,
    'Ampas Kopi': false,
    'Cangkang Telur': false,
    'Lainnya': false,
  };

  
  final TextEditingController _beratController = TextEditingController(text: '2.5');
  String _kondisi = 'Basah';
  final TextEditingController _catatanController = TextEditingController();
  int _catatanLength = 0;

  static const Color _primaryGreen = Color(0xFF2D6A2D);
  static const Color _lightGreen = Color(0xFF4CAF50);
  static const Color _bgGreen = Color(0xFFEEF7EE);

  @override
  void dispose() {
    _beratController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: _primaryGreen),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Manajemen Siklus',
                        style: TextStyle(
                          color: _primaryGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => const RiwayatModal(),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Lihat Riwayat',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Input Limbah',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Catat limbah organik harianmu untuk memulai siklus hijau',
                          style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      'assets/images/sampah.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader(Icons.calendar_today, 'Tanggal Input'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null && picked != _selectedDate) {
                    setState(() {
                      _selectedDate = picked;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFB5D5B5)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                        style: const TextStyle(fontSize: 15),
                      ),
                      const Icon(Icons.calendar_today, color: Color(0xFF2D6A2D), size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: const [
                  Icon(Icons.eco, color: _primaryGreen, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Jenis Sampah',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih satu atau lebih jenis sampah',
                style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFB5D5B5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: _jenisSampah.keys.map((jenis) {
                    return CheckboxListTile(
                      value: _jenisSampah[jenis],
                      onChanged: (bool? value) {
                        setState(() {
                          _jenisSampah[jenis] = value!;
                        });
                      },
                      title: Text(jenis, style: const TextStyle(fontSize: 14)),
                      activeColor: _primaryGreen,
                      checkColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader(Icons.scale, 'Berat Limbah'),
              const SizedBox(height: 4),
              const Text(
                'Masukkan berat limbah',
                style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFB5D5B5)),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        final currentBerat = double.tryParse(_beratController.text.replaceAll(',', '.')) ?? 0;
                        if (currentBerat > 0.5) {
                          setState(() {
                            _beratController.text = (currentBerat - 0.5).toStringAsFixed(1).replaceAll('.', ',');
                          });
                        }
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: _primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.remove, color: Colors.white, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: _beratController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}')),
                              ],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _primaryGreen,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'KG',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        final currentBerat = double.tryParse(_beratController.text.replaceAll(',', '.')) ?? 0;
                        setState(() {
                          _beratController.text = (currentBerat + 0.5).toStringAsFixed(1).replaceAll('.', ',');
                        });
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: _primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader(Icons.note_alt_outlined, 'Catatan (Optional)'),
              const SizedBox(height: 8),
              TextField(
                controller: _catatanController,
                maxLength: 150,
                maxLines: 2,
                onChanged: (value) {
                  setState(() {
                    _catatanLength = value.length;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Contoh: Sisa memasak pada siang hari',
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                  counterText: '$_catatanLength/150',
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader(Icons.camera_alt_outlined, 'Foto Limbah (Optional)'),
              const SizedBox(height: 4),
              const Text(
                'Tambahkan foto untuk dokumentasi',
                style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final XFile? photo = await _picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 1024,
                    maxHeight: 1024,
                  );
                  if (photo != null) {
                    setState(() {
                      _fotoFiles.add(File(photo.path));
                    });
                  }
                },
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: _primaryGreen, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: _fotoFiles.isEmpty
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt_outlined, color: _primaryGreen, size: 40),
                            SizedBox(height: 8),
                            Text(
                              'Ambil Foto',
                              style: TextStyle(
                                color: _primaryGreen,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(Icons.check_circle, color: _primaryGreen, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${_fotoFiles.length} foto(s) dipilih',
                                style: const TextStyle(
                                  color: _primaryGreen,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _fotoFiles.clear();
                                });
                              },
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    String userId;
                    try {
                      userId = UserHelper.userIdRequired;
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('User belum login. Silakan login ulang.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                      return;
                    }

                    // Validasi
                    final selectedJenis = _jenisSampah.entries
                        .where((e) => e.value)
                        .map((e) => e.key)
                        .toList();

                    if (selectedJenis.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pilih minimal 1 jenis sampah!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    final beratText = _beratController.text.replaceAll(',', '.');
                    final berat = double.tryParse(beratText);
                    if (berat == null || berat <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Berat harus lebih dari 0!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    final estimasi = WasteLog.hitungEstimasi(
                      berat: berat,
                      jenisList: selectedJenis,
                      kondisi: _kondisi,
                    );

                    final wasteLog = WasteLog(
                      userId: userId,
                      tanggal: _selectedDate,
                      jenisSampah: selectedJenis,
                      berat: berat,
                      kondisi: _kondisi,
                      catatan: _catatanController.text,
                      estimasi: estimasi,
                    );

                    try {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(
                          child: CircularProgressIndicator(color: _primaryGreen),
                        ),
                      );

                      await _firestoreService.saveWasteLog(wasteLog);

                      if (mounted) Navigator.pop(context);

                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => EstimasiDialog(
                            tanggal: DateTime.now(),
                            jenisList: selectedJenis,
                            berat: berat,
                            estimasi: EstimasiPemanfaatan(
                              kompos: estimasi['kompos'] ?? 0,
                              pakanTernak: estimasi['pakanTernak'] ?? 0,
                              pupukOrganik: estimasi['pupukOrganik'] ?? 0,
                            ),
                          ),
                        );

                        setState(() {
                          _jenisSampah.updateAll((key, value) => false);
                          _beratController.text = '2.5';
                          _kondisi = 'Basah';
                          _catatanController.clear();
                          _catatanLength = 0;
                          _fotoFiles.clear();
                        });
                      }
                    } catch (e) {
                      if (mounted) Navigator.pop(context);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal menyimpan: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'Simpan input Limbah',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: _primaryGreen, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month - 1];
  }
}
