import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_theme.dart';
import 'pages/bahan_page.dart';
import 'pages/favorit_page.dart';
import 'pages/kuliner_page.dart';
import 'pages/menu_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resep Masakan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.orange),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const HalamanUtama(),
    );
  }
}

/// Halaman utama berisi navigasi bawah.
///
/// UAS: setiap tab punya Navigator sendiri (nested navigation), sehingga
/// halaman lanjutan (Daftar Resep, Detail Resep, Hasil Bahan, Peta) dibuka
/// DI DALAM tab dan navigasi bawah tetap terlihat.
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _index = 0;

  // Halaman pertama di setiap tab: Menu, Favorit, Bahan, Kuliner
  final List<Widget> _halamanAwal = const [
    HalamanMenu(),
    HalamanFavorit(),
    HalamanBahan(),
    HalamanKulinerMaps(),
  ];

  // Satu kunci untuk setiap Navigator tab
  late final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    _halamanAwal.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  // Membuat Navigator untuk tab ke-i
  Widget _buatTab(int i) {
    return Navigator(
      key: _navKeys[i],
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => _halamanAwal[i],
      ),
    );
  }

  // Dipanggil saat ikon di navigasi bawah ditekan
  void _pilihTab(int i) {
    if (i == _index) {
      // Tab yang sedang aktif ditekan lagi -> kembali ke halaman awal tab itu
      _navKeys[i].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _index = i);
    }
  }

  // Tombol back Android:
  // 1. mundur di dalam tab, 2. kalau sudah di awal tab -> ke tab Menu, 3. keluar aplikasi
  void _tombolKembali() {
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    } else if (_index != 0) {
      setState(() => _index = 0);
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tombolKembali();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: List.generate(_halamanAwal.length, _buatTab),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFFFE3C2),
          onDestinationSelected: _pilihTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu),
              label: 'Menu',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorit',
            ),
            NavigationDestination(
              icon: Icon(Icons.kitchen_outlined),
              selectedIcon: Icon(Icons.kitchen),
              label: 'Bahan',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront),
              label: 'Kuliner',
            ),
          ],
        ),
      ),
    );
  }
}
