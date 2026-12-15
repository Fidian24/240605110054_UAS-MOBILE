class Meal {
  final String id;
  final String nama;
  final String kategori;
  final String asalNegara;
  final String caraMasak;
  final String fotoUrl;
  final List<String> bahan;

  Meal({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.asalNegara,
    required this.caraMasak,
    required this.fotoUrl,
    this.bahan = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json, {String kategoriDefault = '-'}) {
    final bahan = <String>[];
    for (var i = 1; i <= 20; i++) {
      final b = (json['strIngredient$i'] ?? '').toString().trim();
      final t = (json['strMeasure$i'] ?? '').toString().trim();
      if (b.isNotEmpty) {
        bahan.add(t.isEmpty ? b : '$t $b');
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      nama: json['strMeal'] ?? 'Tanpa Nama',
      kategori: json['strCategory'] ?? kategoriDefault,
      asalNegara: json['strArea'] ?? '-',
      caraMasak: json['strInstructions'] ?? '',
      fotoUrl: json['strMealThumb'] ?? '',
      bahan: bahan,
    );
  }
}

class KategoriMeal {
  final String id;
  final String nama;
  final String fotoUrl;
  final String deskripsi;

  KategoriMeal({
    required this.id,
    required this.nama,
    required this.fotoUrl,
    required this.deskripsi,
  });

  factory KategoriMeal.fromJson(Map<String, dynamic> json) {
    return KategoriMeal(
      id: (json['idCategory'] ?? '').toString(),
      nama: json['strCategory'] ?? '-',
      fotoUrl: json['strCategoryThumb'] ?? '',
      deskripsi: json['strCategoryDescription'] ?? '',
    );
  }
}

class KulinerMalang {
  final String nama;
  final String alamat;
  final double lat;
  final double lon;
  final String fotoUrl;

  KulinerMalang({
    required this.nama,
    required this.alamat,
    required this.lat,
    required this.lon,
    this.fotoUrl = '',
  });

  factory KulinerMalang.fromJson(Map<String, dynamic> json) {
    String displayName = json['display_name'] ?? 'Tempat Makan Malang';
    String namaUtama = (json['name'] != null && json['name'].toString().isNotEmpty)
        ? json['name']
        : displayName.split(',').first;

    return KulinerMalang(
      nama: namaUtama,
      alamat: displayName,
      lat: double.tryParse(json['lat'].toString()) ?? -7.9553,
      lon: double.tryParse(json['lon'].toString()) ?? 112.6145,
    );
  }
}

// ======================= UAS: BAHAN DI RUMAH =======================

/// Satu bahan masakan dari TheMealDB (list.php?i=list)
class BahanMasak {
  final String id;
  final String nama; // nama asli dari API (bahasa Inggris), contoh: "Chicken Breast"
  final String deskripsi;

  BahanMasak({
    required this.id,
    required this.nama,
    this.deskripsi = '',
  });

  factory BahanMasak.fromJson(Map<String, dynamic> json) {
    return BahanMasak(
      id: (json['idIngredient'] ?? '').toString(),
      nama: (json['strIngredient'] ?? '').toString().trim(),
      deskripsi: (json['strDescription'] ?? '').toString(),
    );
  }

  /// Foto bahan ukuran kecil. Format TheMealDB: huruf kecil, spasi diganti "_"
  /// contoh: https://www.themealdb.com/images/ingredients/chicken_breast-small.png
  String get fotoUrl {
    final file = Uri.encodeComponent(nama.toLowerCase().replaceAll(' ', '_'));
    return 'https://www.themealdb.com/images/ingredients/$file-small.png';
  }
}

/// Satu bahan di resep buatan AI
class BahanResepAI {
  final String nama;
  final String takaran;
  final bool dimiliki; // true = bahan ini sudah dipilih pengguna (ada di rumah)

  BahanResepAI({required this.nama, required this.takaran, required this.dimiliki});

  factory BahanResepAI.fromJson(Map<String, dynamic> json) {
    return BahanResepAI(
      nama: (json['nama'] ?? '-').toString(),
      takaran: (json['takaran'] ?? '').toString(),
      dimiliki: json['dimiliki'] == true,
    );
  }
}

/// Satu rekomendasi masakan dari AI (Gemini)
class ResepAI {
  final String nama;
  final String namaInggris; // dipakai untuk mencari foto
  final String deskripsi;
  final String waktu;
  final String porsi;
  final String tingkat;
  final List<String> bahanDipakai; // bahan pilihan pengguna yang dipakai resep ini
  final List<BahanResepAI> bahan; // semua bahan resep + takaran
  final List<String> langkah;
  final String fotoUrl;

  ResepAI({
    required this.nama,
    required this.namaInggris,
    required this.deskripsi,
    required this.waktu,
    required this.porsi,
    required this.tingkat,
    required this.bahanDipakai,
    required this.bahan,
    required this.langkah,
    this.fotoUrl = '',
  });

  factory ResepAI.fromJson(Map<String, dynamic> json) {
    List<String> daftarTeks(dynamic data) =>
        (data as List? ?? []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList();

    return ResepAI(
      nama: (json['nama'] ?? 'Tanpa Nama').toString(),
      namaInggris: (json['nama_inggris'] ?? '').toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
      waktu: (json['waktu'] ?? '-').toString(),
      porsi: (json['porsi'] ?? '-').toString(),
      tingkat: (json['tingkat'] ?? '-').toString(),
      bahanDipakai: daftarTeks(json['bahan_dipakai']),
      bahan: (json['bahan'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(BahanResepAI.fromJson)
          .toList(),
      langkah: daftarTeks(json['langkah']),
    );
  }

  /// Bahan yang masih perlu dibeli
  List<BahanResepAI> get bahanTambahan => bahan.where((b) => !b.dimiliki).toList();

  /// Salinan objek dengan foto yang sudah ditemukan
  ResepAI denganFoto(String url) {
    return ResepAI(
      nama: nama,
      namaInggris: namaInggris,
      deskripsi: deskripsi,
      waktu: waktu,
      porsi: porsi,
      tingkat: tingkat,
      bahanDipakai: bahanDipakai,
      bahan: bahan,
      langkah: langkah,
      fotoUrl: url,
    );
  }
}
