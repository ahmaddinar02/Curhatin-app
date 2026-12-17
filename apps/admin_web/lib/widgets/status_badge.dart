import 'package:flutter/material.dart';

import '../core/admin_theme.dart';

/// Pill badge status yang konsisten untuk role, status aktif/moderasi, dan kategori.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
      case 'berhasil':
      case 'selesai':
      case 'normal':
        return StatusBadge(
          label: _capitalize(status),
          color: const Color(0xFF059669),
          backgroundColor: AdminColors.successSoft,
        );
      case 'admin':
        return const StatusBadge(
          label: 'Admin',
          color: AdminColors.primaryDark,
          backgroundColor: AdminColors.primarySoft,
          icon: Icons.verified_user_rounded,
        );
      case 'user':
        return const StatusBadge(
          label: 'User',
          color: Color(0xFF0369A1),
          backgroundColor: AdminColors.infoSoft,
        );
      case 'disembunyikan':
      case 'sementara':
      case 'sedang':
      case 'ringan':
        return StatusBadge(
          label: _capitalize(status),
          color: const Color(0xFFD97706),
          backgroundColor: AdminColors.warningSoft,
        );
      case 'nonaktif':
      case 'dihapus':
      case 'sampah':
      case 'gagal':
      case 'berat':
        return StatusBadge(
          label: _capitalize(status),
          color: const Color(0xFFDC2626),
          backgroundColor: AdminColors.dangerSoft,
        );
      default:
        return StatusBadge(
          label: _capitalize(status),
          color: AdminColors.primary,
          backgroundColor: AdminColors.primarySoft,
        );
    }
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Format tanggal singkat YYYY-MM-DD HH:mm tanpa ketergantungan package intl.
String formatAdminDateTime(DateTime? dt) {
  if (dt == null) return '-';
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final y = dt.year;
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$d/$m/$y $hh:$mm';
}

String formatAdminDate(DateTime? dt) {
  if (dt == null) return '-';
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final y = dt.year;
  return '$d/$m/$y';
}
