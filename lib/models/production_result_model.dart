import 'package:cloud_firestore/cloud_firestore.dart';

class ProductionResult {
  final String? id;
  final String userId;
  final String jenisHasil;
  final double jumlah;
  final DateTime tanggal;
  final List<String> fotoUrls;

  final String digunakanUntuk;      // "Tanaman Tomat" / "Ayam Petelur" / "Sayuran"
  final String hasilNyata;          // "5 kg tomat" / "12 butir telur/hari"
  final String kualitas;            // "Sangat Bagus" / "Bagus" / "Cukup"
  final String catatanDampak;       // "Tanaman lebih subur, buah besar"
  
  final DateTime createdAt;

  ProductionResult({
    this.id,
    required this.userId,
    required this.jenisHasil,
    required this.jumlah,
    required this.tanggal,
    this.fotoUrls = const [],
    required this.digunakanUntuk,
    required this.hasilNyata,
    required this.kualitas,
    required this.catatanDampak,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert ke Map untuk Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'jenisHasil': jenisHasil,
      'jumlah': jumlah,
      'tanggal': Timestamp.fromDate(tanggal),
      'fotoUrls': fotoUrls,
      'digunakanUntuk': digunakanUntuk,
      'hasilNyata': hasilNyata,
      'kualitas': kualitas,
      'catatanDampak': catatanDampak,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Convert dari Map Firestore
  factory ProductionResult.fromMap(String id, Map<String, dynamic> map) {
    return ProductionResult(
      id: id,
      userId: map['userId'] ?? '',
      jenisHasil: map['jenisHasil'] ?? '',
      jumlah: (map['jumlah'] ?? 0).toDouble(),
      tanggal: (map['tanggal'] as Timestamp).toDate(),
      fotoUrls: List<String>.from(map['fotoUrls'] ?? []),
      digunakanUntuk: map['digunakanUntuk'] ?? '',
      hasilNyata: map['hasilNyata'] ?? '',
      kualitas: map['kualitas'] ?? '',
      catatanDampak: map['catatanDampak'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}