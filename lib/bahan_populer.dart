/// Daftar bahan yang umum ada di dapur rumah, beserta nama Indonesianya.
/// Kunci  = nama bahan persis seperti di TheMealDB (bahasa Inggris)
/// Nilai  = nama yang ditampilkan ke pengguna (bahasa Indonesia)
const Map<String, String> bahanPopuler = {
  'Chicken': 'Ayam',
  'Chicken Breast': 'Dada Ayam',
  'Eggs': 'Telur',
  'Rice': 'Beras / Nasi',
  'Beef': 'Daging Sapi',
  'Minced Beef': 'Daging Giling',
  'Garlic': 'Bawang Putih',
  'Red Onions': 'Bawang Merah',
  'Onion': 'Bawang Bombay',
  'Red Chilli': 'Cabai Merah',
  'Ginger': 'Jahe',
  'Tomatoes': 'Tomat',
  'Potatoes': 'Kentang',
  'Carrots': 'Wortel',
  'Cabbage': 'Kubis',
  'Spinach': 'Bayam',
  'Mushrooms': 'Jamur',
  'Broccoli': 'Brokoli',
  'Cucumber': 'Timun',
  'Prawns': 'Udang',
  'Salmon': 'Ikan Salmon',
  'Tuna': 'Ikan Tuna',
  'Coconut Milk': 'Santan',
  'Soy Sauce': 'Kecap Asin',
  'Lime': 'Jeruk Nipis',
  'Coriander': 'Ketumbar',
  'Peanuts': 'Kacang Tanah',
  'Rice Noodles': 'Bihun',
  'Spaghetti': 'Spageti',
  'Plain Flour': 'Tepung Terigu',
  'Sugar': 'Gula',
  'Milk': 'Susu',
  'Butter': 'Mentega',
  'Cheese': 'Keju',
  'Honey': 'Madu',
  'Banana': 'Pisang',
};

// Versi huruf kecil, supaya pencocokan nama tidak peka huruf besar/kecil
final Map<String, String> _labelKecil = {
  for (final e in bahanPopuler.entries) e.key.toLowerCase(): e.value,
};

/// Nama bahan untuk ditampilkan. Kalau ada terjemahannya pakai bahasa Indonesia,
/// kalau tidak ada tetap pakai nama aslinya.
String labelBahan(String nama) => _labelKecil[nama.toLowerCase()] ?? nama;

/// Apakah bahan ini termasuk bahan populer
bool termasukPopuler(String nama) => _labelKecil.containsKey(nama.toLowerCase());
