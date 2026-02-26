import 'package:flutter/material.dart';

/// NotificationBannerWidget — banner peringatan jika izin notifikasi belum diberikan.
/// Tampil di atas daftar tugas di HomePage.
class NotificationBannerWidget extends StatelessWidget {
  final VoidCallback onTapEnable;

  const NotificationBannerWidget({super.key, required this.onTapEnable});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.tertiary.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_off_outlined,
            color: colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi Belum Aktif',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
                Text(
                  'Aktifkan agar TugasPintar bisa mengingatkanmu.',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTapEnable,
            child: Text(
              'Aktifkan',
              style: TextStyle(color: colorScheme.tertiary),
            ),
          ),
        ],
      ),
    );
  }
}
