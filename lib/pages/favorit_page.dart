import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_pesan.dart';
import 'detail_resep_page.dart';

class HalamanFavorit extends StatelessWidget {
  const HalamanFavorit({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const HeaderOranye(judul: 'Resep Favorit'),
          Expanded(
            child: ValueListenableBuilder<Map<String, Meal>>(
              valueListenable: FavoritStore.favorit,
              builder: (context, data, _) {
                final daftar = data.values.toList();
                if (daftar.isEmpty) {
                  return const StatusPesan(
                    ikon: Icons.favorite_border,
                    pesan:
                        'Belum ada resep favorit.\nTekan ikon hati pada resep untuk menyimpannya.',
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