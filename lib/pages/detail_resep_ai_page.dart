import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../meal_model.dart';

// HALAMAN DETAIL RESEP AI (UAS):
// desain sama dengan Detail Resep (foto besar, label, bahan, cara memasak)
class HalamanDetailResepAI extends StatelessWidget {
  final ResepAI resep;
  final int jumlahBahanPengguna;

  const HalamanDetailResepAI({
    super.key,
    required this.resep,
    required this.jumlahBahanPengguna,
  });

  Widget _labelInfo(IconData ikon, String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE3C2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 16, color: AppColors.orangeDark),
          const SizedBox(width: 6),
          Text(
            teks,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(String teks) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _keterangan(IconData ikon, Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 14, color: warna),
        const SizedBox(width: 4),
        Text(teks, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _barisBahan(BahanResepAI bahan) {
    final teks = bahan.takaran.isEmpty ? bahan.nama : '${bahan.takaran} ${bahan.nama}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: bahan.dimiliki
                ? const Icon(Icons.check_circle, size: 16, color: AppColors.green)
                : const Icon(Icons.shopping_basket, size: 16, color: AppColors.orangeDark),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(teks, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _barisLangkah(int nomor, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$nomor',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(teks, style: const TextStyle(fontSize: 14.5, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _fotoLatar() {
    final polos = Container(
      color: const Color(0xFFF1E7DD),
      child: const Icon(Icons.restaurant, size: 64, color: Colors.grey),
    );
    if (resep.fotoUrl.isEmpty) return polos;
    return Image.network(
      resep.fotoUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => polos,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dipakai = resep.bahanDipakai.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56,
                end: 56,
                bottom: 16,
              ),
              title: Text(
                resep.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _fotoLatar(),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _labelInfo(Icons.kitchen, 'Pakai $dipakai dari $jumlahBahanPengguna bahan'),
                      _labelInfo(Icons.schedule, resep.waktu),
                      _labelInfo(Icons.people_alt_outlined, resep.porsi),
                      _labelInfo(Icons.signal_cellular_alt, resep.tingkat),
                    ],
                  ),
                  if (resep.deskripsi.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      resep.deskripsi,
                      style: const TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.textDark),
                    ),
                  ],
                  _judulBagian('Bahan-bahan'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        _keterangan(Icons.check_circle, AppColors.green, 'Sudah ada di rumah'),
                        _keterangan(Icons.shopping_basket, AppColors.orangeDark, 'Perlu dibeli'),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: resep.bahan.isEmpty
                        ? const Text('Tidak ada data bahan.')
                        : Column(children: resep.bahan.map(_barisBahan).toList()),
                  ),
                  _judulBagian('Cara Memasak'),
                  if (resep.langkah.isEmpty)
                    const Text('Tidak ada instruksi.')
                  else
                    ...List.generate(
                      resep.langkah.length,
                      (i) => _barisLangkah(i + 1, resep.langkah[i]),
                    ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Resep dibuat oleh AI. Takaran dan waktu dapat disesuaikan.',
                          style: TextStyle(fontSize: 11.5, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
