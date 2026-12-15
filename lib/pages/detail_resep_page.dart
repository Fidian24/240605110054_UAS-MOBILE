import 'package:flutter/material.dart';
import '../api_service.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/status_pesan.dart';

class HalamanDetailResep extends StatefulWidget {
  final Meal meal;

  const HalamanDetailResep({super.key, required this.meal});

  @override
  State<HalamanDetailResep> createState() => _HalamanDetailResepState();
}

class _HalamanDetailResepState extends State<HalamanDetailResep> {
  final ApiService _apiService = ApiService();
  late Future<Meal> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _apiService.ambilDetailResep(widget.meal.id);
  }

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

  Widget _isiDetail() {
    return FutureBuilder<Meal>(
      future: _detail,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: StatusPesan(
              ikon: Icons.wifi_off,
              pesan: 'Gagal memuat detail resep.',
              tombol: 'Coba Lagi',
              onTombol: () {
                setState(() {
                  _detail = _apiService.ambilDetailResep(widget.meal.id);
                });
              },
            ),
          );
        }

        final meal = snapshot.data!;
        final langkah = meal.caraMasak
            .split(RegExp(r'\r?\n'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (meal.kategori != '-') _labelInfo(Icons.category, meal.kategori),
                  if (meal.asalNegara != '-') _labelInfo(Icons.public, meal.asalNegara),
                ],
              ),
              _judulBagian('Bahan-bahan'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: meal.bahan.isEmpty
                    ? const Text('Tidak ada data bahan.')
                    : Column(
                        children: meal.bahan
                            .map(
                              (b) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 2),
                                      child: Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: AppColors.green,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(b, style: const TextStyle(fontSize: 14)),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              _judulBagian('Cara Memasak'),
              if (langkah.isEmpty)
                const Text('Tidak ada instruksi.')
              else
                ...langkah.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(l, style: const TextStyle(fontSize: 14.5, height: 1.5)),
                  ),
                ),
            ],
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
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            actions: [
              ValueListenableBuilder<Map<String, Meal>>(
                valueListenable: FavoritStore.favorit,
                builder: (context, data, _) {
                  final fav = data.containsKey(widget.meal.id);
                  return IconButton(
                    color: Colors.white,
                    icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                    onPressed: () => FavoritStore.toggle(widget.meal),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56,
                end: 56,
                bottom: 16,
              ),
              title: Text(
                widget.meal.nama,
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
                  Image.network(
                    widget.meal.fotoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFF1E7DD),
                      child: const Icon(Icons.restaurant, size: 64, color: Colors.grey),
                    ),
                  ),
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
          SliverToBoxAdapter(child: _isiDetail()),
        ],
      ),
    );
  }
}