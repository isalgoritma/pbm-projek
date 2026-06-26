import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String? id;
  final String userId;
  final String tipe; // "Saya punya" atau "Saya butuh"
  final String namaBarang;
  final String jumlahBarang;
  final String lokasi;
  final List<String> fotoUrls;
  final String status; // "tersedia", "menunggu", "selesai"
  final DateTime createdAt;

  PostModel({
    this.id,
    required this.userId,
    required this.tipe,
    required this.namaBarang,
    required this.jumlahBarang,
    required this.lokasi,
    this.fotoUrls = const [],
    this.status = 'tersedia',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tipe': tipe,
      'namaBarang': namaBarang,
      'jumlahBarang': jumlahBarang,
      'lokasi': lokasi,
      'fotoUrls': fotoUrls,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory PostModel.fromMap(String id, Map<String, dynamic> map) {
    return PostModel(
      id: id,
      userId: map['userId'] ?? '',
      tipe: map['tipe'] ?? '',
      namaBarang: map['namaBarang'] ?? '',
      jumlahBarang: map['jumlahBarang'] ?? '',
      lokasi: map['lokasi'] ?? '',
      fotoUrls: List<String>.from(map['fotoUrls'] ?? []),
      status: map['status'] ?? 'tersedia',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}