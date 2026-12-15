import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Memotong bagian bawah menjadi gelombang (scalloped edge) seperti di desain Figma:
/// 6 gelombang selebar layar, tiap gelombang berupa potongan lingkaran yang landai.
class ScallopClipper extends CustomClipper<Path> {
  final double depth; // kedalaman gelombang (px)
  final double lebarGigi; // lebar target tiap gelombang (px)

  const ScallopClipper({this.depth = 15, this.lebarGigi = 65});

  @override
  Path getClip(Size size) {
    final path = Path();
    final tepi = size.height - depth;
    final jumlah = math.max(1, (size.width / lebarGigi).round());
    final w = size.width / jumlah;

    // Radius lingkaran dari lebar (w) dan kedalaman (depth) gelombang
    final r = (w * w / 4 + depth * depth) / (2 * depth);

    path.moveTo(0, 0);
    path.lineTo(0, tepi);
    for (var i = 0; i < jumlah; i++) {
      path.arcToPoint(
        Offset((i + 1) * w, tepi),
        radius: Radius.circular(r),
        clockwise: false,
      );
    }
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant ScallopClipper oldClipper) =>
      oldClipper.depth != depth || oldClipper.lebarGigi != lebarGigi;
}

class HeaderOranye extends StatelessWidget {
  /// Kedalaman gelombang di tepi bawah header (harus sama dengan depth di ScallopClipper)
  static const double lekuk = 15;

  final String judul;
  final bool tombolKembali;
  final Widget? bawah;

  const HeaderOranye({
    super.key,
    required this.judul,
    this.tombolKembali = false,
    this.bawah,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const ScallopClipper(depth: lekuk),
      child: Container(
        width: double.infinity,
        color: AppColors.orange,
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    tombolKembali
                        ? IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : const SizedBox(width: 48),
                    Expanded(
                      child: Text(
                        judul,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              if (bawah != null) bawah!,
              const SizedBox(height: 14 + lekuk),
            ],
          ),
        ),
      ),
    );
  }
}