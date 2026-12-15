import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../api_service.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';
import '../widgets/status_pesan.dart';
import 'peta_page.dart';

class _JenisMakanan {
  final String label;
  final IconData ikon;
  const _JenisMakanan(this.label, this.ikon);
}

const List<_JenisMakanan> _daftarJenis = [
  _JenisMakanan('Bakso', Icons.ramen_dining),
  _JenisMakanan('Rawon', Icons.dinner_dining),
  _JenisMakanan('Sate', Icons.kebab_dining),
  _JenisMakanan('Soto', Icons.soup_kitchen),
  _JenisMakanan('Nasi', Icons.rice_bowl),
];

// HALAMAN KULINER MALANG: pencarian, GPS, urutan jarak, foto tempat, peta di dalam aplikasi
class HalamanKulinerMaps extends StatefulWidget {
  const HalamanKulinerMaps({super.key});

  @override
  State<HalamanKulinerMaps> createState() => _HalamanKulinerMapsState();
}

class _HalamanKulinerMapsState extends State<HalamanKulinerMaps> {
  final ApiService _apiService = ApiService();
  final TextEditingController _cariController =
      TextEditingController(text: 'bakso');
  late Future<List<KulinerMalang>> _dataKuliner;
  String _keywordAktif = 'bakso';

  bool _isLoading = false;
  String? _errorMessage;
  Position? _posisiSekarang;
  bool _urutTerdekat = true;

  @override
  void initState() {
    super.initState();
    _dataKuliner = _apiService.ambilKulinerMalang('bakso');
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _cari([String? kata]) {
    var keyword = (kata ?? _cariController.text).trim();
    if (keyword.isEmpty) keyword = 'bakso';
    FocusScope.of(context).unfocus();
    setState(() {
      _cariController.text = keyword;
      _keywordAktif = keyword.toLowerCase();
      _dataKuliner = _apiService.ambilKulinerMalang(keyword);
    });
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('GPS tidak aktif. Mohon aktifkan layanan lokasi.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen. Ubah di pengaturan.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );

      if (!mounted) return;
      setState(() => _posisiSekarang = position);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _hitungJarakMeter(double latTujuan, double lonTujuan) {
    if (_posisiSekarang == null) return 0.0;
    return Geolocator.distanceBetween(
      _posisiSekarang!.latitude,
      _posisiSekarang!.longitude,
      latTujuan,
      lonTujuan,
    );
  }

  String _formatJarak(double meter) {
    if (meter < 1000) return '${meter.round()} m';
    return '${(meter / 1000).toStringAsFixed(1)} km';
  }

  // Buka peta DI DALAM aplikasi (ada tombol back di header)
  void _bukaPeta(KulinerMalang tempat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanPeta(
          tempat: tempat,
          userLat: _posisiSekarang?.latitude,
          userLon: _posisiSekarang?.longitude,
        ),
      ),
    );
  }

  IconData _ikonKeyword() {
    for (final j in _daftarJenis) {
      if (j.label.toLowerCase() == _keywordAktif) return j.ikon;
    }
    return Icons.restaurant;
  }

  // Ambil 2 bagian alamat setelah nama tempat (contoh: "Jalan X, Kel. Y")
  String _areaSingkat(String alamat) {
    final bagian = alamat
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (bagian.length <= 1) return alamat;
    return bagian.skip(1).take(2).join(', ');
  }

  // ---------------- HEADER ----------------
  Widget _tombolGps() {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _isLoading ? null : _getLocation,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.orange,
                    ),
                  )
                : Icon(
                    _posisiSekarang != null
                        ? Icons.my_location
                        : Icons.location_searching,
                    color: AppColors.orange,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _chipJenis(_JenisMakanan jenis) {
    final aktif = _keywordAktif == jenis.label.toLowerCase();
    return GestureDetector(
      onTap: () => _cari(jenis.label),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: aktif ? AppColors.orangeDark : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: aktif ? Colors.white : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(
              jenis.ikon,
              color: aktif ? Colors.white : AppColors.orange,
              size: 26,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            jenis.label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    // Tepi bawah bergelombang (scalloped), sama seperti desain Figma
    return ClipPath(
      clipper: const ScallopClipper(depth: HeaderOranye.lekuk),
      child: Container(
        width: double.infinity,
        color: AppColors.orange,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20 + HeaderOranye.lekuk),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.restaurant, color: AppColors.orangeDark),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Hi, Pecinta Kuliner',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _tombolGps(),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Mau makan apa\nhari ini di Malang?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _cariController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _cari(),
                  decoration: InputDecoration(
                    hintText: 'Cari tempat makan (bakso, rawon, sate)...',
                    hintStyle: const TextStyle(fontSize: 13),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: AppColors.orange),
                      onPressed: _cari,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _daftarJenis.map(_chipJenis).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- JUDUL DAFTAR ----------------
  Widget _judulDaftar() {
    final gpsAktif = _posisiSekarang != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tempat Makan di Malang',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              if (gpsAktif)
                TextButton.icon(
                  onPressed: () => setState(() => _urutTerdekat = !_urutTerdekat),
                  icon: Icon(
                    _urutTerdekat ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                  ),
                  label: Text(_urutTerdekat ? 'Terdekat' : 'Terjauh'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.orangeDark),
                )
              else
                TextButton(
                  onPressed: _isLoading ? null : _getLocation,
                  style: TextButton.styleFrom(foregroundColor: AppColors.orangeDark),
                  child: const Text('Aktifkan GPS'),
                ),
            ],
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            )
          else
            Text(
              gpsAktif
                  ? (_urutTerdekat
                      ? 'Diurutkan dari jarak terdekat ke terjauh'
                      : 'Diurutkan dari jarak terjauh ke terdekat')
                  : 'Aktifkan GPS untuk melihat jarak dan urutan terdekat',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  // ---------------- KARTU TEMPAT ----------------
  // Latar kartu: foto tempat (kalau ada), kalau tidak ada pakai warna + ikon
  Widget _latarKartu(KulinerMalang tempat, Color warna) {
    final latarPolos = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [warna, Color.lerp(warna, Colors.black, 0.4)!],
        ),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 0, top: 30),
          child: Transform.translate(
            offset: const Offset(12, 0),
            child: Icon(
              _ikonKeyword(),
              size: 96,
              color: Colors.white.withAlpha(46),
            ),
          ),
        ),
      ),
    );

    if (tempat.fotoUrl.isEmpty) return latarPolos;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          tempat.fotoUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return latarPolos;
          },
          errorBuilder: (context, error, stackTrace) => latarPolos,
        ),
        // Lapisan gelap supaya tulisan putih tetap terbaca di atas foto
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
              stops: [0.35, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  Widget _kartuTempat(KulinerMalang tempat, int index) {
    final gpsAktif = _posisiSekarang != null;
    final warna = AppColors.cardColors[index % AppColors.cardColors.length];
    final jarakText = gpsAktif
        ? _formatJarak(_hitungJarakMeter(tempat.lat, tempat.lon))
        : 'Lihat Peta';

    return Material(
      color: warna,
      elevation: 3,
      shadowColor: Colors.black.withAlpha(70),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _bukaPeta(tempat),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _latarKartu(tempat, warna),
            if (gpsAktif && _urutTerdekat && index == 0)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Terdekat',
                    style: TextStyle(
                      color: AppColors.orangeDark,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.near_me, size: 16, color: AppColors.red),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tempat.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: Colors.white.withAlpha(200)),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          _areaSingkat(tempat.alamat),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(210),
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(60),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          gpsAktif ? Icons.directions_walk : Icons.map,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          jarakText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- DAFTAR (FutureBuilder: loading, success, error) ----------------
  Widget _sliverDaftar() {
    return FutureBuilder<List<KulinerMalang>>(
      future: _dataKuliner,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.orange),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: StatusPesan(
              ikon: Icons.wifi_off,
              pesan: 'Gagal memuat data tempat makan.',
              tombol: 'Coba Lagi',
              onTombol: () => _cari(_keywordAktif),
            ),
          );
        }

        final daftar = List<KulinerMalang>.of(snapshot.data ?? []);
        if (daftar.isEmpty) {
          return const SliverToBoxAdapter(
            child: StatusPesan(
              ikon: Icons.search_off,
              pesan: 'Tempat makan tidak ditemukan di area Malang.',
            ),
          );
        }

        // URUTKAN BERDASARKAN JARAK JIKA GPS SUDAH AKTIF
        if (_posisiSekarang != null) {
          daftar.sort((a, b) {
            final hasil = _hitungJarakMeter(a.lat, a.lon)
                .compareTo(_hitungJarakMeter(b.lat, b.lon));
            return _urutTerdekat ? hasil : -hasil;
          });
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.82,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _kartuTempat(daftar[index], index),
              childCount: daftar.length,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _header()),
          SliverToBoxAdapter(child: _judulDaftar()),
          _sliverDaftar(),
        ],
      ),
    );
  }
}