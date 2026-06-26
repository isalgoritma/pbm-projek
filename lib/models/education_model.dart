class EducationModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final String content;
  final String imageUrl;
  final int readTime;
  final List<String> references;

  EducationModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.content,
    required this.imageUrl,
    required this.readTime,
    this.references = const [],
  });
}

class EducationData {
  static List<EducationModel> getAllEducations() {
    return [
      EducationModel(
        id: '1',
        title: 'Cara Membuat Kompos dari Limbah Dapur',
        category: 'Kompos',
        description: 'Ubah limbah dapur menjadi kompos berkualitas untuk tanaman',
        imageUrl: 'https://images.unsplash.com/photo-1582298521167-09631b1f5595?w=400',
        readTime: 5,
        references: [
          'Kementerian Pertanian - "Panduan Kompos Rumah Tangga" 2024',
          'Jurnal Pertanian - "Pemanfaatan Limbah Organik" Vol.12',
        ],
        content: '''Limbah dapur organik ternyata bisa dimanfaatkan menjadi kompos yang bermanfaat untuk tanaman. Berikut panduan lengkap cara membuat kompos dari limbah dapur:

LANGKAH-LANGKAH:

1. Kumpulkan limbah dapur seperti sisa sayuran, buah, dan nasi

2. Cuci bersih limbah untuk menghilangkan kotoran dan bakteri

3. Potong kecil-kecil limbah agar cepat terurai

4. Masukkan ke dalam wadah kompos dan tambahkan aktivator

5. Aduk secara teratur setiap 2-3 hari sekali

6. Dalam 2-4 minggu, kompos sudah siap digunakan

TIPS:
• Jaga kelembaban kompos
• Jangan masukkan daging atau tulang
• Simpan di tempat teduh''',
      ),

      EducationModel(
        id: '2',
        title: 'Panduan Ternak Ayam untuk Pemula',
        category: 'Ternak',
        description: 'Tips mudah beternak ayam di rumah',
        imageUrl: 'https://images.unsplash.com/photo-1548550023-2bdb3c5a3e7f?w=400',
        readTime: 7,
        references: [
          'Dinas Peternakan - "Budidaya Ayam Kampung" 2023',
          'IPB University - "Manajemen Pemeliharaan Ayam"',
        ],
        content: '''Beternak ayam bisa menjadi sumber penghasilan tambahan. Berikut panduan untuk pemula:

PERSIAPAN:

1. Siapkan kandang yang layak (minimal 1m² untuk 4-5 ekor)

2. Pilih bibit ayam berkualitas (usia 1-7 hari)

3. Sediakan pakan (voer untuk ayam usia 0-2 bulan)

4. Vaksinasi wajib (ND dan AI)

PEMELIHARAAN:

1. Berikan pakan 2-3 kali sehari

2. Ganti air minum setiap hari

3. Bersihkan kandang secara rutin

4. Pantau kesehatan ayam

PANEN:
• Ayam pedaging: 30-40 hari
• Ayam petelur: mulai bertelur usia 5-6 bulan''',
      ),

      EducationModel(
        id: '3',
        title: 'Panduan Menanam Tomat Sendiri di Rumah',
        category: 'Tanaman',
        description: 'Cara menanam tomat di rumah dengan menggunakan pupuk organik hasil limbah dapur',
        imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadc486?w=400',
        readTime: 6,
        references: [
          'Balitsa - "Budidaya Tomat Organik" 2024',
          'Universitas Brawijaya - "Pertanian Berkelanjutan"',
        ],
        content: '''Menanam tomat di rumah sangat mudah dan menguntungkan. Berikut panduannya:

PERSIAPAN:

1. Siapkan benih tomat berkualitas

2. Semai benih di tray semai (2-3 minggu)

3. Siapkan media tanam:
   - 3 bagian tanah
   - 2 bagian kompos
   - 1 bagian sekam

PENANAMAN:

1. Pindah tanam ke pot/polybag (ukuran 30cm)

2. Tanam di tempat yang mendapat sinar matahari penuh

3. Berikan ajir/turus untuk penyangga

PERAWATAN:

1. Siram pagi dan sore

2. Pupuk dengan kompos setiap 2 minggu

3. Pangkas tunas samping

4. Panen setelah 60-75 hari''',
      ),

      EducationModel(
        id: '4',
        title: 'Panduan Menanam Terong Sendiri di Rumah',
        category: 'Tanaman',
        description: 'Cara menanam terong di rumah dengan menggunakan pupuk organik hasil limbah dapur',
        imageUrl: 'https://images.unsplash.com/photo-1604542031651-512e480c6b1e?w=400',
        readTime: 6,
        references: [
          'Balitsa - "Budidaya Terong" 2023',
          'Kementerian Pertanian - "Sayuran Organik"',
        ],
        content: '''Terong mudah ditanam dan produktif. Berikut cara menanamnya:

PERSIAPAN:

1. Siapkan benih terong unggul

2. Semai benih 3-4 minggu sebelum tanam

3. Siapkan media tanam campuran tanah dan kompos

PENANAMAN:

1. Pindah tanam ke pot besar (minimal 40cm)

2. Jarak tanam 60-70cm antar tanaman

3. Pasang ajir untuk penyangga

PERAWATAN:

1. Siram rutin pagi hari

2. Pupuk organik setiap 2 minggu

3. Pangkas daun tua

4. Panen pertama usia 60-70 hari

5. Panen selanjutnya setiap 3-4 hari''',
      ),

      EducationModel(
        id: '5',
        title: 'Membuat Pupuk Organik Cair (POC)',
        category: 'Kompos',
        description: 'Resep mudah membuat pupuk cair dari sisa-sisa dapur untuk tanaman subur',
        imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?w=400',
        readTime: 5,
        references: [
          'LIPI - "Teknologi Pupuk Organik Cair" 2024',
          'Jurnal Agroteknologi - "Efektivitas POC"',
        ],
        content: '''Pupuk Organik Cair (POC) mudah dibuat dan sangat bermanfaat untuk tanaman.

BAHAN:
• 2 kg limbah sayur/buah
• 200 gram gula merah
• 10 liter air
• EM4 10ml

CARA MEMBUAT:

1. Potong kecil limbah organik

2. Larutkan gula dalam air

3. Tambahkan EM4, aduk rata

4. Masukkan limbah ke ember

5. Tuang larutan gula

6. Tutup rapat (anaerob)

7. Fermentasi 10-14 hari

8. Buka setiap 2 hari untuk gas

CARA PAKAI:
• Encerkan 1:10
• Siram setiap 7-10 hari
• Dosis: 200-500ml per tanaman''',
      ),

      EducationModel(
        id: '6',
        title: 'Budidaya Maggot BSF dari Limbah',
        category: 'Ternak',
        description: 'Panduan lengkap budidaya Black Soldier Fly untuk pakan ternak bernutrisi tinggi',
        imageUrl: 'https://images.unsplash.com/photo-1535591273668-578e31182c4f?w=400',
        readTime: 8,
        references: [
          'IPB University - "Budidaya Maggot BSF" 2024',
          'Kementerian KP - "Pakan Alternatif Ternak"',
        ],
        content: '''Maggot BSF adalah larva lalat Black Soldier Fly yang kaya protein untuk pakan ternak.

SIKLUS HIDUP:
Telur → Larva (14-18 hari) → Pre-pupa → Pupa → Lalat

PERSIAPAN:

1. Siapkan biofarm untuk lalat bertelur

2. Sediakan rearing box untuk larva

3. Siapkan pakan: limbah sayur & buah

BUDIDAYA:

1. Taruh lalat dewasa di biofarm

2. Berikan papan bertelur (kardus bergelombang)

3. Pindahkan telur ke rearing box

4. Beri pakan limbah organik

5. Panen maggot umur 14-18 hari

KANDUNGAN NUTRISI:
• Protein: 40-45%
• Lemak: 30-35%
• Kalsium: 5-7%''',
      ),
    ];
  }

  static List<String> getCategories() {
    return ['Kompos', 'Tanaman', 'Ternak', 'Lainnya'];
  }

  static List<EducationModel> getByCategory(String category) {
    if (category == 'Semua' || category == 'Lainnya') {
      return getAllEducations();
    }
    return getAllEducations().where((e) => e.category == category).toList();
  }

  static List<EducationModel> search(String query) {
    final q = query.toLowerCase();
    return getAllEducations().where((e) {
      return e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
    }).toList();
  }
}