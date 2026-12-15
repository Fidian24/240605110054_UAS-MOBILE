import 'package:flutter/material.dart';
import '../api_service.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/status_pesan.dart';
import 'daftar_resep_page.dart';

class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key});

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  final ApiService _apiService = ApiService();
  final TextEditingController _cariController = TextEditingController();
  late Future<List<KategoriMeal>> _dataKategori;

  @override
  void initState() {
    super.initState();
    _dataKategori = _apiService.ambilKategori();
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _cariResep() {
    final kata = _cariController.text.trim();
    if (kata.isEmpty) return;
    FocusScope.of(context).unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HalamanDaftarResep(kataCari: kata)),
    );
  }

  void _bukaKategori(KategoriMeal kategori, List<KategoriMeal> semua) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanDaftarResep(
          kategoriAwal: kategori.nama,
          daftarKategori: semua.map((e) => e.nama).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Menu Resep',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _cariController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _cariResep(),
              decoration: InputDecoration(
                hintText: 'Cari resep (contoh: ayam, sapi, ikan, pasta)...',
                hintStyle: const TextStyle(fontSize: 13),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: AppColors.orange),
                  onPressed: _cariResep,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<KategoriMeal>>(
              future: _dataKategori,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.orange),
                  );
                }
                if (snapshot.hasError) {
                  return StatusPesan(
                    ikon: Icons.wifi_off,
                    pesan: 'Gagal memuat kategori resep.',
                    tombol: 'Coba Lagi',
                    onTombol: () {
                      setState(() {
                        _dataKategori = _apiService.ambilKategori();
                      });
                    },
                  );
                }
                final daftar = snapshot.data ?? [];
                if (daftar.isEmpty) {
                  return const StatusPesan(
                    ikon: Icons.search_off,
                    pesan: 'Kategori tidak ditemukan.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final kategori = daftar[index];
                    final warna =
                        AppColors.cardColors[index % AppColors.cardColors.length];
                    return _KartuKategori(
                      kategori: kategori,
                      warna: warna,
                      onTap: () => _bukaKategori(kategori, daftar),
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

class _KartuKategori extends StatelessWidget {
  final KategoriMeal kategori;
  final Color warna;
  final VoidCallback onTap;

  const _KartuKategori({
    required this.kategori,
    required this.warna,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: warna,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 118,
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kategori.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kategori.deskripsi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(217),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Image.network(
                      kategori.fotoUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.restaurant,
                        color: Colors.white54,
                        size: 48,
                      ),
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
}