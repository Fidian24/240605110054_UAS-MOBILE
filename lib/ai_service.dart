import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'meal_model.dart';
import 'kunci_api.dart' as kunci; 

/// Layanan AI (Google Gemini) untuk merekomendasikan masakan dari bahan di rumah.
class AiService {
static const String _geminiKey = kunci.geminiKey;

  // JANGAN DIUBAH: penanda "belum diisi"
  static const String _penanda = 'ISI_API_KEY_GEMINI_DI_SINI';

  // Model dicoba berurutan. Kalau model pertama tidak tersedia (404), pakai model berikutnya.
  static const List<String> _daftarModel = [
    'gemini-3.5-flash-lite',
    'gemini-flash-latest',
    'gemini-3.8-flash',
  ];

  static const String _base = 'https://generativelanguage.googleapis.com/v1beta/models';

  static bool get _adaKey => _geminiKey.isNotEmpty && _geminiKey != _penanda;

  // ---------------- PROMPT ----------------
  String _buatPrompt(List<String> bahan, List<String> hindari) {
    final daftar = bahan.map((b) => '- $b').join('\n');
    final bagianHindari = hindari.isEmpty
        ? ''
        : '\nJangan ulangi masakan berikut: ${hindari.join(', ')}.\n';

    return '''
Kamu adalah asisten resep masakan rumahan. Pengguna punya bahan berikut di rumah:
$daftar

Tugas:
1. Berikan 3 rekomendasi masakan yang memakai SEBANYAK MUNGKIN bahan di atas dalam SATU masakan.
   Utamakan masakan yang memakai semua bahan. Urutkan dari yang paling banyak memakai bahan pengguna.
2. Boleh menambah bahan lain, tetapi seminimal mungkin. Garam, gula, minyak goreng, dan air dianggap selalu ada.
3. Utamakan masakan Indonesia jika cocok. Gunakan bahasa Indonesia yang mudah dipahami.
4. Tulis 5 sampai 10 langkah memasak yang jelas.
$bagianHindari
Jawab HANYA dengan JSON valid, tanpa teks lain dan tanpa ```, dengan format:
{
  "rekomendasi": [
    {
      "nama": "nama masakan",
      "nama_inggris": "nama masakan dalam bahasa Inggris, 2-4 kata",
      "deskripsi": "1-2 kalimat singkat",
      "waktu": "contoh: 25 menit",
      "porsi": "contoh: 2 porsi",
      "tingkat": "Mudah / Sedang / Sulit",
      "bahan_dipakai": ["bahan dari daftar pengguna yang dipakai, tulis persis seperti di daftar"],
      "bahan": [
        {"nama": "nama bahan", "takaran": "contoh: 2 butir", "dimiliki": true}
      ],
      "langkah": ["langkah 1", "langkah 2"]
    }
  ]
}
Isi "dimiliki" dengan true jika bahan itu berasal dari daftar pengguna, selain itu false.
''';
  }

  // ---------------- PANGGIL GEMINI ----------------
  Future<String> _tanyaGemini(String prompt) async {
    if (!_adaKey) {
      throw Exception('API key Gemini belum diisi.\nBuka lib/ai_service.dart lalu isi _geminiKey.');
    }

    final body = json.encode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
    });

    for (final model in _daftarModel) {
      final http.Response response;
      try {
        response = await http
            .post(
              Uri.parse('$_base/$model:generateContent'),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': _geminiKey,
              },
              body: body,
            )
            .timeout(const Duration(seconds: 60));
      } on TimeoutException {
        throw Exception('AI terlalu lama menjawab. Coba lagi.');
      } catch (_) {
        throw Exception('Tidak dapat terhubung ke AI. Periksa koneksi internet.');
      }

      if (response.statusCode == 200) {
        return _ambilTeks(response.body);
      }

      debugPrint('Gemini ($model) error ${response.statusCode}: ${response.body}');
      if (response.statusCode == 404) continue; // model tidak tersedia -> coba model berikutnya
      if (response.statusCode == 400 || response.statusCode == 403) {
        throw Exception('API key Gemini tidak valid. Periksa kembali key di lib/ai_service.dart.');
      }
      if (response.statusCode == 429) {
        throw Exception('Kuota AI sedang habis. Tunggu sebentar lalu coba lagi.');
      }
      if (response.statusCode >= 500) {
        throw Exception('Server AI sedang sibuk. Coba lagi beberapa saat.');
      }
      throw Exception('Gagal menghubungi AI (${response.statusCode}).');
    }
    throw Exception('Model AI tidak tersedia. Ganti nama model di lib/ai_service.dart.');
  }

  // Ambil teks jawaban dari respons Gemini: candidates[0].content.parts[].text
  String _ambilTeks(String responseBody) {
    final data = json.decode(responseBody) as Map<String, dynamic>;
    final kandidat = (data['candidates'] as List?) ?? [];
    if (kandidat.isEmpty) throw Exception('AI tidak memberi jawaban. Coba lagi.');

    final konten = (kandidat.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?;
    final parts = (konten?['parts'] as List?) ?? [];
    return parts
        .whereType<Map<String, dynamic>>()
        .where((p) => p['thought'] != true)
        .map((p) => (p['text'] ?? '').toString())
        .join();
  }

  // Ambil bagian JSON saja (dari "{" pertama sampai "}" terakhir), lalu ubah ke objek Dart
  List<ResepAI> _ubahKeResep(String teks) {
    final awal = teks.indexOf('{');
    final akhir = teks.lastIndexOf('}');
    if (awal < 0 || akhir <= awal) {
      throw Exception('Format jawaban AI tidak dikenali. Coba lagi.');
    }

    final Map<String, dynamic> data;
    try {
      data = json.decode(teks.substring(awal, akhir + 1)) as Map<String, dynamic>;
    } on FormatException {
      throw Exception('Format jawaban AI tidak dikenali. Coba lagi.');
    }

    return ((data['rekomendasi'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ResepAI.fromJson)
        .toList();
  }

  // ---------------- FUNGSI UTAMA ----------------
  /// Minta rekomendasi masakan dari daftar bahan.
  /// [hindari] = nama masakan yang sudah pernah ditampilkan (untuk "Rekomendasi Lain").
  Future<List<ResepAI>> rekomendasiResep(List<String> bahan, {List<String> hindari = const []}) async {
    final teks = await _tanyaGemini(_buatPrompt(bahan, hindari));
    final daftar = _ubahKeResep(teks);
    if (daftar.isEmpty) return daftar;

    // Hanya hitung bahan_dipakai yang benar-benar ada di daftar pengguna
    final bahanKecil = bahan.map((b) => b.toLowerCase()).toSet();
    final rapi = daftar.map((r) {
      final dipakai = r.bahanDipakai.where((b) => bahanKecil.contains(b.toLowerCase())).toList();
      return ResepAI(
        nama: r.nama,
        namaInggris: r.namaInggris,
        deskripsi: r.deskripsi,
        waktu: r.waktu,
        porsi: r.porsi,
        tingkat: r.tingkat,
        bahanDipakai: dipakai,
        bahan: r.bahan,
        langkah: r.langkah,
      );
    }).toList();

    // Urutkan: paling banyak memakai bahan pengguna, lalu paling sedikit bahan tambahan
    rapi.sort((a, b) {
      final banding = b.bahanDipakai.length.compareTo(a.bahanDipakai.length);
      return banding != 0 ? banding : a.bahanTambahan.length.compareTo(b.bahanTambahan.length);
    });

    // Cari foto setiap masakan secara paralel
    return Future.wait(rapi.map((r) async => r.denganFoto(await _cariFoto(r))));
  }

  // ---------------- FOTO MASAKAN ----------------
  // 1. Pexels (kalau API key diisi di api_service.dart)  2. TheMealDB  3. kosong (pakai ikon)
  Future<String> _cariFoto(ResepAI resep) async {
    final kata = resep.namaInggris.isNotEmpty ? resep.namaInggris : resep.nama;

    if (ApiService.pexelsKey.isNotEmpty) {
      try {
        final url = Uri.https('api.pexels.com', '/v1/search', {
          'query': '$kata food',
          'per_page': '1',
        });
        final response = await http.get(url, headers: {'Authorization': ApiService.pexelsKey});
        if (response.statusCode == 200) {
          final data = json.decode(response.body) as Map<String, dynamic>;
          final foto = (data['photos'] as List?) ?? [];
          if (foto.isNotEmpty) {
            final src = (foto.first as Map<String, dynamic>)['src'] as Map<String, dynamic>?;
            final alamat = (src?['large'] ?? src?['medium'] ?? '').toString();
            if (alamat.isNotEmpty) return alamat;
          }
        }
      } catch (e) {
        debugPrint('Foto Pexels gagal: $e');
      }
    }

    try {
      final hasil = await ApiService().ambilDataResep(kata);
      if (hasil.isNotEmpty) return hasil.first.fotoUrl;
    } catch (e) {
      debugPrint('Foto TheMealDB gagal: $e');
    }
    return '';
  }
}
