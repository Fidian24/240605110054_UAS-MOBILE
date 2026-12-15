import 'package:flutter/material.dart';
import '../app_theme.dart';

class StatusPesan extends StatelessWidget {
  final IconData ikon;
  final String pesan;
  final String? tombol;
  final VoidCallback? onTombol;

  const StatusPesan({
    super.key,
    required this.ikon,
    required this.pesan,
    this.tombol,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: AppColors.orangeSoft),
            const SizedBox(height: 12),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppColors.textDark),
            ),
            if (tombol != null && onTombol != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onTombol,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(tombol!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}