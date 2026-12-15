import 'package:flutter/material.dart';
import 'meal_model.dart';

class AppColors {
  static const Color orange = Color(0xFFF7941D);
  static const Color orangeDark = Color(0xFFD9741A);
  static const Color orangeSoft = Color(0xFFFFB955);
  static const Color red = Color(0xFFD9381E);
  static const Color green = Color(0xFF5BA346);
  static const Color background = Color(0xFFFFF8F1);
  static const Color textDark = Color(0xFF2E2A27);

  // Warna kartu kategori (oranye, raspberry, oranye tua, cokelat gelap)
  static const List<Color> cardColors = [
    Color(0xFFF7941D),
    Color(0xFFC2455E),
    Color(0xFFCC6A2A),
    Color(0xFF3B3331),
  ];
}

/// Penyimpanan resep favorit (di memori selama aplikasi berjalan)
class FavoritStore {
  FavoritStore._();

  static final ValueNotifier<Map<String, Meal>> favorit =
      ValueNotifier<Map<String, Meal>>({});

  static bool isFavorit(String id) => favorit.value.containsKey(id);

  static void toggle(Meal meal) {
    final data = Map<String, Meal>.from(favorit.value);
    if (data.containsKey(meal.id)) {
      data.remove(meal.id);
    } else {
      data[meal.id] = meal;
    }
    favorit.value = data;
  }
}