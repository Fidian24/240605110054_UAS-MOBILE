# Aplikasi Resep Masakan dan Rekomendasi Kuliner di Malang (UAS)

Lanjutan project UTS Mobile Programming — Fidian Trisnawati (240605110054).

## Cara menjalankan
1. Isi API key Gemini di `lib/ai_service.dart` (baris `_geminiKey`).
2. (Opsional, disarankan) Isi API key Pexels di `lib/api_service.dart` (baris `pexelsKey`) untuk foto masakan.
3. Jalankan:
```
flutter pub get
flutter run
```

## Perubahan untuk UAS

### 1. Halaman baru: Bahan di Rumah + Rekomendasi AI (tab ke-3, setelah Favorit)
- `lib/pages/bahan_page.dart` — pilih bahan yang ada di rumah (grid bahan bergambar dari
  TheMealDB `list.php?i=list`, nama Indonesia + Inggris, pencarian, bisa menulis bahan sendiri,
  maksimal 8 bahan).
- `lib/ai_service.dart` — mengirim daftar bahan ke Google Gemini (`generateContent`),
  meminta jawaban JSON, mengubahnya menjadi objek Dart, mengurutkan dari resep yang paling
  banyak memakai bahan pengguna, lalu mencari foto (Pexels → TheMealDB) secara paralel.
- `lib/pages/rekomendasi_ai_page.dart` — kartu rekomendasi (foto, "Pakai 3 dari 4 bahan",
  waktu, porsi, tingkat, bahan yang perlu dibeli) + tombol "Rekomendasi Lain".
- `lib/pages/detail_resep_ai_page.dart` — detail resep AI: bahan (centang hijau = sudah ada,
  keranjang = perlu dibeli) dan langkah memasak bernomor.
- `lib/meal_model.dart` — class baru `BahanMasak`, `BahanResepAI`, `ResepAI`.
- `lib/bahan_populer.dart` — daftar bahan populer dan terjemahan nama bahan.

### 2. Perbaikan navigasi
- `lib/main.dart` — setiap tab punya `Navigator` sendiri (nested navigation), sehingga
  navigasi bawah tetap terlihat di halaman lanjutan (Daftar Resep, Detail Resep,
  Rekomendasi AI, Peta).
- Menekan ikon tab yang sedang aktif → kembali ke halaman awal tab itu.
- Tombol back Android (`PopScope`): mundur di dalam tab → ke tab Menu → keluar aplikasi.
