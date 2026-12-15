import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'meal_model.dart';
import 'kunci_api.dart' as kunci; 

class ApiService {
  static const String _base = 'https://www.themealdb.com/api/json/v1/1';

  static const String _mapillaryToken = 'MLY|28884803424518860|a3db6bea5e11d8f9e620f4ba7f954d06';

  static const String pexelsKey = kunci.pexelsKey;


  static const String _penanda = 'ISI_TOKEN_MAPILLARY_DI_SINI';

  static bool get _adaMapillary =>
      _mapillaryToken.isNotEmpty && _mapillaryToken != _penanda;

  static bool get _adaPexels => pexelsKey.isNotEmpty;

  Future<Map<String, dynamic>> _getJson(Uri url, {Map<String, String>? headers}) async {
    final response = await http.get(url, headers: headers);
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  // Daftar kategori (Beef, Chicken, dst)
  Future<List<KategoriMeal>> ambilKategori() async {
    final data = await _getJson(Uri.parse('$_base/categories.php'));
    final list = (data['categories'] as List?) ?? [];
    return list
        .map((e) => KategoriMeal.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Cari resep berdasarkan kata kunci
  Future<List<Meal>> ambilDataResep(String kata) async {
    final data = await _getJson(
      Uri.parse('$_base/search.php?s=${Uri.encodeComponent(kata)}'),
    );
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Daftar resep berdasarkan kategori
  Future<List<Meal>> ambilMakananByKategori(String kategori) async {
    final data = await _getJson(
      Uri.parse('$_base/filter.php?c=${Uri.encodeComponent(kategori)}'),
    );
    final list = (data['meals'] as List?) ?? [];
    return list
        .map((e) => Meal.fromJson(
              e as Map<String, dynamic>,
              kategoriDefault: kategori,
            ))
        .toList();
  }

  // Detail resep lengkap (bahan + cara masak)
  Future<Meal> ambilDetailResep(String id) async {
    final data = await _getJson(Uri.parse('$_base/lookup.php?i=$id'));
    final list = (data['meals'] as List?) ?? [];
    if (list.isEmpty) {
      throw Exception('Resep tidak ditemukan');
    }
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }

  // ======================= UAS: BAHAN DI RUMAH =======================

  // Daftar semua bahan yang tersedia di TheMealDB
  Future<List<BahanMasak>> ambilDaftarBahan() async {
    final data = await _getJson(Uri.parse('$_base/list.php?i=list'));
    final list = (data['meals'] as List?) ?? [];
    return list
        .map((e) => BahanMasak.fromJson(e as Map<String, dynamic>))
        .where((b) => b.nama.isNotEmpty)
        .toList();
  }

  // Tempat makan di Malang (OpenStreetMap) + foto lokasi (Mapillary)
  // + foto makanan cadangan (Pexels, kalau key diisi)
  Future<List<KulinerMalang>> ambilKulinerMalang(String keyword) async {
    final daftar = await _ambilDariOsm(keyword);

    if (!_adaMapillary && !_adaPexels) {
      debugPrint('Token Mapillary belum diisi di api_service.dart -> tanpa foto');
      return daftar;
    }

    final fotoMakanan = _adaPexels ? await _daftarFotoMakanan(keyword) : <String>[];

    final hasil = await Future.wait(
      List.generate(daftar.length, (i) async {
        final t = daftar[i];
        var foto = '';

        if (_adaMapillary) {
          foto = await _fotoMapillary(t.lat, t.lon);
        }
        if (foto.isEmpty && fotoMakanan.isNotEmpty) {
          foto = fotoMakanan[i % fotoMakanan.length];
        }

        return KulinerMalang(
          nama: t.nama,
          alamat: t.alamat,
          lat: t.lat,
          lon: t.lon,
          fotoUrl: foto,
        );
      }),
    );

    return hasil;
  }

  // Foto jalan/lokasi terdekat dari Mapillary di sekitar koordinat tempat
  Future<String> _fotoMapillary(double lat, double lon) async {
    // Coba radius kecil dulu (~65 m), lalu lebih lebar (~200 m)
    for (final r in [0.0006, 0.0018]) {
      try {
        final url = Uri.https('graph.mapillary.com', '/images', {
          'access_token': _mapillaryToken,
          'fields': 'id,thumb_1024_url,geometry',
          'bbox': '${lon - r},${lat - r},${lon + r},${lat + r}',
          'limit': '10',
        });
        final response = await http.get(url);
        if (response.statusCode != 200) {
          debugPrint('Mapillary error ${response.statusCode}: ${response.body}');
          return '';
        }

        final data = json.decode(response.body) as Map<String, dynamic>;
        final list = (data['data'] as List?) ?? [];

        String terbaik = '';
        double jarakTerbaik = double.infinity;
        for (final e in list) {
          final m = e as Map<String, dynamic>;
          final foto = (m['thumb_1024_url'] ?? '').toString();
          final koordinat =
              ((m['geometry'] as Map<String, dynamic>?)?['coordinates'] as List?);
          if (foto.isEmpty || koordinat == null || koordinat.length < 2) continue;

          final dLon = (koordinat[0] as num).toDouble() - lon;
          final dLat = (koordinat[1] as num).toDouble() - lat;
          final jarak = dLon * dLon + dLat * dLat;
          if (jarak < jarakTerbaik) {
            jarakTerbaik = jarak;
            terbaik = foto;
          }
        }
        if (terbaik.isNotEmpty) return terbaik;
      } catch (e) {
        debugPrint('Mapillary gagal: $e');
        return '';
      }
    }
    return '';
  }

  // Foto makanan cadangan dari Pexels
  Future<List<String>> _daftarFotoMakanan(String keyword) async {
    try {
      final url = Uri.https('api.pexels.com', '/v1/search', {
        'query': '$keyword indonesian food',
        'per_page': '15',
      });
      final response = await http.get(url, headers: {'Authorization': pexelsKey});
      if (response.statusCode != 200) {
        debugPrint('Pexels error ${response.statusCode}');
        return [];
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = (data['photos'] as List?) ?? [];
      return list
          .map((e) => ((e as Map<String, dynamic>)['src'] as Map<String, dynamic>?)?['medium']
              ?.toString() ??
              '')
          .where((e) => e.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Pexels gagal: $e');
      return [];
    }
  }

  Future<List<KulinerMalang>> _ambilDariOsm(String keyword) async {
    final url = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': '$keyword Malang',
      'format': 'json',
      'limit': '20',
    });

    final response = await http.get(
      url,
      headers: kIsWeb ? null : {'User-Agent': 'resep_masakan_app'},
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data tempat makan');
    }
    final list = json.decode(response.body) as List;
    return list
        .map((e) => KulinerMalang.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}