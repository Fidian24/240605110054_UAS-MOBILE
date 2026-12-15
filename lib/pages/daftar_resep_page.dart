import 'package:flutter/material.dart';
import '../api_service.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_pesan.dart';
import 'detail_resep_page.dart';

class HalamanDaftarResep extends StatefulWidget {
  final String? kategoriAwal;
  final String? kataCari;
  final List<String> daftarKategori;

  const HalamanDaftarResep({
    super.key,
    this.kategoriAwal,
    this.kataCari,
    this.daftarKategori = const [],
  });

  @override
  State<HalamanDaftarResep> createState() => _HalamanDaftarResepState();
}

class _HalamanDaftarResepState extends State<HalamanDaftarResep> {
  final ApiService _apiService = ApiService();
  late Future<List<Meal>> _data;
  String? _kategoriAktif;

  @override
  void initState() {
    super.initState();
    _kategoriAktif = widget.kategoriAwal;
    _muat();
  }

  void _muat() {
    if (_kategoriAktif != null) {
      _data = _apiService.ambilMakananByKategori(_kategoriAktif!);
    } else {
      _data = _apiService.ambilDataResep(widget.kataCari ?? '');
    }
  }

  void _pilihKategori(String nama) {
    setState(() {
      _kategoriAktif = nama;
      _muat();
    });
  }

  Widget _barisChip() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.daftarKategori.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final nama = widget.daftarKategori[index];
          final aktif = nama == _kategoriAktif;
          return GestureDetector(
            onTap: () => _pilihKategori(nama),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: aktif ? AppColors.orangeDark : Colors.white.withAlpha(64),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                nama,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kata = widget.kataCari ?? '';
    final judul = _kategoriAktif ?? 'Hasil: $kata';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          HeaderOranye(
            judul: judul,
            tombolKembali: true,
            bawah: widget.daftarKategori.isEmpty ? null : _barisChip(),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _data,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.orange),
                  );
                }
                if (snapshot.hasError) {
                  return StatusPesan(
                    ikon: Icons.wifi_off,
                    pesan: 'Gagal memuat data resep!',
                    tombol: 'Coba Lagi',
                    onTombol: () => setState(_muat),
                  );
                }
                final daftar = snapshot.data ?? [];
                if (daftar.isEmpty) {
                  return const StatusPesan(
                    ikon: Icons.search_off,
                    pesan: 'Resep tidak ditemukan.',
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final makanan = daftar[index];
                    return MealCard(
                      meal: makanan,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HalamanDetailResep(meal: makanan),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}