import 'package:flutter/material.dart';
import '../ai_service.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';
import '../widgets/status_pesan.dart';
import 'detail_resep_ai_page.dart';

// HALAMAN REKOMENDASI AI (UAS):
// AI (Gemini) merekomendasikan masakan yang memakai sebanyak mungkin bahan pilihan pengguna
class HalamanRekomendasiAI extends StatefulWidget {
  final List<String> bahanDipilih;

  const HalamanRekomendasiAI({super.key, required this.bahanDipilih});

  @override
  State<HalamanRekomendasiAI> createState() => _HalamanRekomendasiAIState();
}

class _HalamanRekomendasiAIState extends State<HalamanRekomendasiAI> {
  final AiService _aiService = AiService();
  late Future<List<ResepAI>> _data;

  // Nama masakan yang sudah pernah ditampilkan, supaya "Rekomendasi Lain" tidak mengulang
  final List<String> _sudahDitampilkan = [];
  List<String> _terakhir = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _muat() {
    _data = _aiService
        .rekomendasiResep(widget.bahanDipilih, hindari: List.of(_sudahDitampilkan))
        .then((hasil) {
      _terakhir = hasil.map((r) => r.nama).toList();
      return hasil;
    });
  }

  void _rekomendasiLain() {
    setState(() {
      _sudahDitampilkan.addAll(_terakhir);
      _muat();
    });
  }

  void _bukaDetail(ResepAI resep) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanDetailResepAI(
          resep: resep,
          jumlahBahanPengguna: widget.bahanDipilih.length,
        ),
      ),
    );
  }

  // Baris bahan terpilih di dalam header (gaya sama dengan chip Daftar Resep)
  Widget _barisChip() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.bahanDipilih.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(64),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  widget.bahanDipilih[index],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tampilanLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.orange),
            SizedBox(height: 16),
            Text(
              'AI sedang meracik resep dari bahanmu...',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.textDark),
            ),
            SizedBox(height: 4),
            Text(
              'Biasanya butuh 5–15 detik',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judulDaftar() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rekomendasi Masakan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          Text(
            'Diurutkan dari yang paling banyak memakai bahanmu',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _bagianBawah() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        children: [
          OutlinedButton.icon(
            onPressed: _rekomendasiLain,
            icon: const Icon(Icons.refresh),
            label: const Text('Rekomendasi Lain'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.orangeDark,
              side: const BorderSide(color: AppColors.orange),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome, size: 14, color: Colors.grey),
              SizedBox(width: 4),
              Flexible(
                child: Text(
                  'Resep dibuat oleh AI. Takaran dan waktu dapat disesuaikan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
              ),
            ],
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
          HeaderOranye(
            judul: 'Rekomendasi AI',
            tombolKembali: true,
            bawah: _barisChip(),
          ),
          Expanded(
            child: FutureBuilder<List<ResepAI>>(
              future: _data,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _tampilanLoading();
                }
                if (snapshot.hasError) {
                  return StatusPesan(
                    ikon: Icons.wifi_off,
                    pesan: snapshot.error.toString().replaceAll('Exception: ', ''),
                    tombol: 'Coba Lagi',
                    onTombol: () => setState(_muat),
                  );
                }
                final daftar = snapshot.data ?? [];
                if (daftar.isEmpty) {
                  return StatusPesan(
                    ikon: Icons.no_food,
                    pesan: 'AI belum menemukan masakan dari bahan ini.\nCoba tambah bahan lain.',
                    tombol: 'Coba Lagi',
                    onTombol: () => setState(_muat),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _judulDaftar(),
                    ...daftar.map(
                      (resep) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _KartuResepAI(
                          resep: resep,
                          jumlahBahanPengguna: widget.bahanDipilih.length,
                          onTap: () => _bukaDetail(resep),
                        ),
                      ),
                    ),
                    _bagianBawah(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- KARTU REKOMENDASI ----------------
class _KartuResepAI extends StatelessWidget {
  final ResepAI resep;
  final int jumlahBahanPengguna;
  final VoidCallback onTap;

  const _KartuResepAI({
    required this.resep,
    required this.jumlahBahanPengguna,
    required this.onTap,
  });

  Widget _latarPolos() {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.orange, AppColors.orangeDark],
        ),
      ),
      child: Icon(Icons.restaurant, size: 64, color: Colors.white.withAlpha(120)),
    );
  }

  Widget _infoKecil(IconData ikon, String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE3C2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: AppColors.orangeDark),
          const SizedBox(width: 4),
          Text(
            teks,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dipakai = resep.bahanDipakai.length;
    final semua = dipakai >= jumlahBahanPengguna;
    final tambahan = resep.bahanTambahan;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  resep.fotoUrl.isEmpty
                      ? _latarPolos()
                      : Image.network(
                          resep.fotoUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(color: const Color(0xFFF1E7DD));
                          },
                          errorBuilder: (context, error, stackTrace) => _latarPolos(),
                        ),
                  Positioned(
                    top: 10,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: semua ? AppColors.green : AppColors.orangeDark,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Pakai $dipakai dari $jumlahBahanPengguna bahan',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resep.nama,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (resep.deskripsi.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      resep.deskripsi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Colors.grey, height: 1.35),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoKecil(Icons.schedule, resep.waktu),
                      _infoKecil(Icons.people_alt_outlined, resep.porsi),
                      _infoKecil(Icons.signal_cellular_alt, resep.tingkat),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        tambahan.isEmpty ? Icons.check_circle : Icons.shopping_basket,
                        size: 16,
                        color: tambahan.isEmpty ? AppColors.green : AppColors.orangeDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tambahan.isEmpty
                              ? 'Semua bahan sudah ada di rumah'
                              : 'Perlu beli: ${tambahan.map((b) => b.nama).join(', ')}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: tambahan.isEmpty ? AppColors.green : AppColors.orangeDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
