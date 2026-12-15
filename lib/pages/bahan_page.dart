import 'package:flutter/material.dart';
import '../api_service.dart';
import '../app_theme.dart';
import '../bahan_populer.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';
import '../widgets/status_pesan.dart';
import 'rekomendasi_ai_page.dart';

// HALAMAN BAHAN DI RUMAH (UAS):
// pengguna memilih bahan yang ada di rumah, lalu AI merekomendasikan masakan
class HalamanBahan extends StatefulWidget {
  const HalamanBahan({super.key});

  @override
  State<HalamanBahan> createState() => _HalamanBahanState();
}

class _HalamanBahanState extends State<HalamanBahan> {
  /// Batas jumlah bahan yang dipilih
  static const int _maksBahan = 8;

  final ApiService _apiService = ApiService();
  final TextEditingController _cariController = TextEditingController();
  late Future<List<BahanMasak>> _dataBahan;

  String _kataCari = '';

  /// Bahan yang dipilih pengguna (kunci = nama bahan dari API)
  final Map<String, BahanMasak> _dipilih = {};

  @override
  void initState() {
    super.initState();
    _dataBahan = _apiService.ambilDaftarBahan();
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _cari(String teks) {
    setState(() => _kataCari = teks.trim().toLowerCase());
  }

  void _hapusPencarian() {
    _cariController.clear();
    FocusScope.of(context).unfocus();
    _cari('');
  }

  void _pilihBahan(BahanMasak bahan) {
    if (_dipilih.containsKey(bahan.nama)) {
      setState(() => _dipilih.remove(bahan.nama));
      return;
    }
    if (_dipilih.length >= _maksBahan) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Maksimal $_maksBahan bahan sekaligus')),
        );
      return;
    }
    setState(() => _dipilih[bahan.nama] = bahan);
  }

  void _bukaHasil() {
    if (_dipilih.isEmpty) return;
    FocusScope.of(context).unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanRekomendasiAI(
          // Kirim nama bahan dalam bahasa Indonesia ke AI
          bahanDipilih: _dipilih.keys.map(labelBahan).toList(),
        ),
      ),
    );
  }

  /// Bahan yang tidak ada di daftar (contoh: tempe, kecap manis) bisa ditulis sendiri
  void _tambahBahanSendiri() {
    final teks = _cariController.text.trim();
    if (teks.isEmpty) return;
    final nama = teks[0].toUpperCase() + teks.substring(1);
    _pilihBahan(BahanMasak(id: 'manual', nama: nama));
    _hapusPencarian();
  }

  /// Tanpa kata kunci: tampilkan bahan populer.
  /// Dengan kata kunci: cari di semua bahan (nama Inggris maupun Indonesia).
  List<BahanMasak> _saring(List<BahanMasak> semua) {
    if (_kataCari.isEmpty) {
      final petaNama = {for (final b in semua) b.nama.toLowerCase(): b};
      return bahanPopuler.keys
          .map((nama) => petaNama[nama.toLowerCase()])
          .whereType<BahanMasak>()
          .toList();
    }

    final hasil = semua.where((b) {
      return b.nama.toLowerCase().contains(_kataCari) ||
          labelBahan(b.nama).toLowerCase().contains(_kataCari);
    }).toList();

    // Bahan populer diletakkan paling atas
    hasil.sort((a, b) {
      final pa = termasukPopuler(a.nama) ? 0 : 1;
      final pb = termasukPopuler(b.nama) ? 0 : 1;
      return pa != pb ? pa.compareTo(pb) : a.nama.compareTo(b.nama);
    });
    return hasil;
  }

  // ---------------- HEADER ----------------
  Widget _kolomCari() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _cariController,
        textInputAction: TextInputAction.search,
        onChanged: _cari,
        decoration: InputDecoration(
          hintText: 'Cari atau tulis bahan (ayam, tempe, telur)...',
          hintStyle: const TextStyle(fontSize: 13),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          suffixIcon: _kataCari.isEmpty
              ? const Icon(Icons.search, color: AppColors.orange)
              : IconButton(
                  icon: const Icon(Icons.close, color: AppColors.orange),
                  onPressed: _hapusPencarian,
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---------------- JUDUL DAFTAR ----------------
  Widget _judulDaftar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _kataCari.isEmpty ? 'Bahan Populer' : 'Hasil Pencarian Bahan',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  _dipilih.isEmpty
                      ? 'Pilih bahan yang ada di rumahmu'
                      : '${_dipilih.length} bahan dipilih (maks. $_maksBahan)',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          if (_dipilih.isNotEmpty)
            TextButton(
              onPressed: () => setState(_dipilih.clear),
              style: TextButton.styleFrom(foregroundColor: AppColors.orangeDark),
              child: const Text('Hapus Semua'),
            ),
        ],
      ),
    );
  }

  // ---------------- DAFTAR BAHAN (FutureBuilder: loading, success, error) ----------------
  Widget _isiDaftar() {
    return FutureBuilder<List<BahanMasak>>(
      future: _dataBahan,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          );
        }
        if (snapshot.hasError) {
          return StatusPesan(
            ikon: Icons.wifi_off,
            pesan: 'Gagal memuat daftar bahan.',
            tombol: 'Coba Lagi',
            onTombol: () {
              setState(() {
                _dataBahan = _apiService.ambilDaftarBahan();
              });
            },
          );
        }

        final daftar = _saring(snapshot.data ?? []);

        // Tampilkan tombol "Tambah sendiri" kalau kata kunci tidak sama persis dengan bahan mana pun
        final adaPersis = daftar.any((b) =>
            b.nama.toLowerCase() == _kataCari || labelBahan(b.nama).toLowerCase() == _kataCari);
        final bolehTambah = _kataCari.isNotEmpty && !adaPersis;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _judulDaftar()),
            if (bolehTambah) SliverToBoxAdapter(child: _tombolTambahSendiri()),
            if (daftar.isEmpty && !bolehTambah)
              const SliverToBoxAdapter(
                child: StatusPesan(
                  ikon: Icons.search_off,
                  pesan: 'Bahan tidak ditemukan.',
                ),
              )
            else if (daftar.isEmpty)
              const SliverToBoxAdapter(child: SizedBox.shrink())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final bahan = daftar[index];
                      return _KartuBahan(
                        bahan: bahan,
                        dipilih: _dipilih.containsKey(bahan.nama),
                        onTap: () => _pilihBahan(bahan),
                      );
                    },
                    childCount: daftar.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tombolTambahSendiri() {
    final teks = _cariController.text.trim();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _tambahBahanSendiri,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.add_circle, color: AppColors.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tambahkan "$teks" sebagai bahan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- PANEL BAWAH: bahan terpilih + tombol cari ----------------
  Widget _chipDipilih(BahanMasak bahan) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE3C2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            labelBahan(bahan.nama),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _pilihBahan(bahan),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, size: 16, color: AppColors.orangeDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panelBawah() {
    final daftar = _dipilih.values.toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: daftar.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => _chipDipilih(daftar[index]),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _bukaHasil,
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                'Tanya Resep ke AI (${daftar.length} bahan)',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          HeaderOranye(judul: 'Bahan di Rumah', bawah: _kolomCari()),
          Expanded(child: _isiDaftar()),
          if (_dipilih.isNotEmpty) _panelBawah(),
        ],
      ),
    );
  }
}

// ---------------- KARTU BAHAN ----------------
class _KartuBahan extends StatelessWidget {
  final BahanMasak bahan;
  final bool dipilih;
  final VoidCallback onTap;

  const _KartuBahan({
    required this.bahan,
    required this.dipilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = labelBahan(bahan.nama);
    final adaTerjemahan = label != bahan.nama;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: dipilih ? const Color(0xFFFFF1E0) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? AppColors.orange : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
              child: Column(
                children: [
                  Expanded(
                    child: Image.network(
                      bahan.fotoUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.eco,
                        color: AppColors.green,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (adaTerjemahan)
                    Text(
                      bahan.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                ],
              ),
            ),
            if (dipilih)
              const Positioned(
                top: 6,
                right: 6,
                child: Icon(Icons.check_circle, color: AppColors.green, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}
