import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/production_result_model.dart';
import 'package:pbm_projek/utils/user_helper.dart';

class CatatHasilModal extends StatefulWidget {
  final VoidCallback? onSave;

  const CatatHasilModal({super.key, this.onSave});

  @override
  State<CatatHasilModal> createState() => _CatatHasilModalState();
}

class _CatatHasilModalState extends State<CatatHasilModal> {
  final FirestoreService _firestoreService = FirestoreService();

  String? _selectedJenis;
  final TextEditingController _jumlahController = TextEditingController();
  DateTime? _selectedDate;
  final List<String> _fotoList = [];

  // FIELD BARU
  final TextEditingController _digunakanUntukController = TextEditingController();
  final TextEditingController _hasilNyataController = TextEditingController();
  String? _selectedKualitas;
  final TextEditingController _catatanDampakController = TextEditingController();

  static const Color _primaryGreen = Color(0xFF2D6A2D);

  final List<String> _jenisHasilList = [
    'Kompos',
    'Pupuk Organik',
    'Pakan Ternak',
    'Maggot BSF',
    'Lainnya',
  ];

  final List<String> _kualitasList = [
    'Sangat Bagus',
    'Bagus',
    'Cukup',
    'Kurang',
  ];

  @override
  void dispose() {
    _jumlahController.dispose();
    _digunakanUntukController.dispose();
    _hasilNyataController.dispose();
    _catatanDampakController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Catat Hasil Produksi',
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
              const Divider(color: Color(0xFFB5D5B5)),
              const SizedBox(height: 20),

              // Jenis Hasil
              _buildDropdown(
                'Jenis Hasil:',
                _selectedJenis,
                _jenisHasilList,
                (value) => setState(() => _selectedJenis = value),
              ),
              const SizedBox(height: 16),

              // Jumlah
              _buildJumlahInput(),
              const SizedBox(height: 16),

              // Digunakan Untuk
              _buildTextField(
                'Digunakan Untuk:',
                _digunakanUntukController,
                'Contoh: Tanaman Tomat, Ayam Petelur',
              ),
              const SizedBox(height: 16),

              // Hasil Nyata
              _buildTextField(
                'Hasil Nyata:',
                _hasilNyataController,
                'Contoh: 5 kg tomat, 12 butir telur/hari',
              ),
              const SizedBox(height: 16),

              // Kualitas
              _buildDropdown(
                'Kualitas:',
                _selectedKualitas,
                _kualitasList,
                (value) => setState(() => _selectedKualitas = value),
              ),
              const SizedBox(height: 16),

              // Catatan Dampak
              _buildTextField(
                'Catatan Dampak:',
                _catatanDampakController,
                'Contoh: Tanaman lebih subur, buah besar',
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Tanggal
              _buildTanggalInput(),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_selectedJenis == null || _selectedJenis!.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pilih jenis hasil!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    if (_jumlahController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Masukkan jumlah!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    final jumlah = double.tryParse(_jumlahController.text);
                    if (jumlah == null || jumlah <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Jumlah harus lebih dari 0!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    if (_digunakanUntukController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Isi "Digunakan Untuk"!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    if (_hasilNyataController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Isi "Hasil Nyata"!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    if (_selectedKualitas == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pilih kualitas!'),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                      return;
                    }

                    try {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) =>
                            const Center(child: CircularProgressIndicator()),
                      );

                      final userId = UserHelper.userId;
                      if (userId == null) {
                        if (mounted) Navigator.pop(context);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('User belum login'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                        return;
                      }

                      final productionResult = ProductionResult(
                        userId: userId, 
                        jenisHasil: _selectedJenis!,
                        jumlah: jumlah,
                        tanggal: _selectedDate ?? DateTime.now(),
                        digunakanUntuk: _digunakanUntukController.text,
                        hasilNyata: _hasilNyataController.text,
                        kualitas: _selectedKualitas!,
                        catatanDampak: _catatanDampakController.text,
                      );

                      await _firestoreService.saveProductionResult(productionResult);

                      if (mounted) Navigator.pop(context);

                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Berhasil!'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Jenis: $_selectedJenis'),
                                Text('Jumlah: ${_jumlahController.text} kg'),
                                Text('Untuk: ${_digunakanUntukController.text}'),
                                Text('Hasil: ${_hasilNyataController.text}'),
                                Text('Kualitas: $_selectedKualitas'),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                  widget.onSave?.call();
                                },
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFB5D5B5)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: const Text('Pilih'),
              isExpanded: true,
              items: items.map((String item) {
                return DropdownMenuItem<String>(value: item, child: Text(item));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJumlahInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jumlah:',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFB5D5B5)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _jumlahController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: '00',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: const Text(
                  'kg',
                  style: TextStyle(fontSize: 15, color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildTanggalInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tanggal:',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _selectDate(context),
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
                  _selectedDate != null
                      ? DateFormat('dd MMMM yyyy').format(_selectedDate!)
                      : 'tgl Bulan thn',
                  style: TextStyle(
                    fontSize: 15,
                    color: _selectedDate != null ? Colors.black87 : Colors.grey,
                  ),
                ),
                Icon(Icons.calendar_today, color: _primaryGreen, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}