import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_theme.dart';
import '../meal_model.dart';
import '../widgets/header_oranye.dart';

class HalamanPeta extends StatelessWidget {
  final KulinerMalang tempat;
  final double? userLat;
  final double? userLon;

  const HalamanPeta({
    super.key,
    required this.tempat,
    this.userLat,
    this.userLon,
  });

  Future<void> _bukaGoogleMaps(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${tempat.lat},${tempat.lon}',
    );
    var berhasil = false;
    try {
      berhasil = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      berhasil = false;
    }
    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka Google Maps')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final titikTempat = LatLng(tempat.lat, tempat.lon);
    final adaUser = userLat != null && userLon != null;

    // Peta mulai tepat di bawah gelombang header, supaya gelombang menimpa peta
    final atas = MediaQuery.of(context).padding.top + 56 + 14;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: atas),
              Expanded(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: titikTempat,
                    initialZoom: 16,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.resep_masakan_app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: titikTempat,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            Icons.location_on,
                            color: AppColors.red,
                            size: 44,
                          ),
                        ),
                        if (adaUser)
                          Marker(
                            point: LatLng(userLat!, userLon!),
                            width: 26,
                            height: 26,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                decoration: const BoxDecoration(color: Colors.white),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tempat.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tempat.alamat,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _bukaGoogleMaps(context),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text('Buka di aplikasi Google Maps'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: HeaderOranye(judul: tempat.nama, tombolKembali: true),
          ),
        ],
      ),
    );
  }
}