import 'package:cloud_firestore/cloud_firestore.dart';

class WasteLog {
  final String? id;
  final String userId;
  final DateTime tanggal;
  final List<String> jenisSampah;
  final double berat;
  final String kondisi;
  final String catatan;
  final List<String> fotoUrls;
  final Map<String, double> estimasi; // kompos, pakan, pupuk
  final DateTime createdAt;
  

  WasteLog({
    this.id,
    required this.userId,
    required this.tanggal,
    required this.jenisSampah,
    required this.berat,
    required this.kondisi,
    required this.catatan,
    this.fotoUrls = const [],
    this.estimasi = const {},
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert ke Map untuk Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tanggal': Timestamp.fromDate(tanggal),
      'jenisSampah': jenisSampah,
      'berat': berat,
      'kondisi': kondisi,
      'catatan': catatan,
      'fotoUrls': fotoUrls,
      'estimasi': estimasi,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Convert dari Map Firestore
  factory WasteLog.fromMap(String id, Map<String, dynamic> map) {
    return WasteLog(
      id: id,
      userId: map['userId'] ?? '',
      tanggal: (map['tanggal'] as Timestamp).toDate(),
      jenisSampah: List<String>.from(map['jenisSampah'] ?? []),
      berat: (map['berat'] ?? 0).toDouble(),
      kondisi: map['kondisi'] ?? '',
      catatan: map['catatan'] ?? '',
      fotoUrls: List<String>.from(map['fotoUrls'] ?? []),
      estimasi: Map<String, double>.from(map['estimasi'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Hitung estimasi otomatis
  static Map<String, double> hitungEstimasi({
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

    return {
      'kompos': double.parse((berat * faktorKompos).toStringAsFixed(2)),
      'pakanTernak': double.parse((berat * faktorPakan).toStringAsFixed(2)),
      'pupukOrganik': double.parse((berat * faktorPupuk).toStringAsFixed(2)),
    };
  }
}