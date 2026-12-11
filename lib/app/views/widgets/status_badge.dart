import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../utils/formatters.dart';

/// Chip status booking dengan warna yang membedakan tiap status secara jelas.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final style = _styleForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.foreground.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.foreground),
          const SizedBox(width: 4),
          Text(
            Formatters.formatStatus(status),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }

  _StatusStyle _styleForStatus(String value) {
    switch (value) {
      case BookingConstants.statusMenunggu:
        return const _StatusStyle(
          foreground: Color(0xFFE65100),
          background: Color(0xFFFFF3E0),
          icon: Icons.schedule,
        );
      case BookingConstants.statusDikonfirmasi:
        return const _StatusStyle(
          foreground: Color(0xFF1565C0),
          background: Color(0xFFE3F2FD),
          icon: Icons.check_circle_outline,
        );
      case BookingConstants.statusSelesai:
        return const _StatusStyle(
          foreground: Color(0xFF2E7D32),
          background: Color(0xFFE8F5E9),
          icon: Icons.task_alt,
        );
      case BookingConstants.statusBatal:
        return const _StatusStyle(
          foreground: Color(0xFFC62828),
          background: Color(0xFFFFEBEE),
          icon: Icons.cancel_outlined,
        );
      default:
        return const _StatusStyle(
          foreground: Color(0xFF455A64),
          background: Color(0xFFECEFF1),
          icon: Icons.info_outline,
        );
    }
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.foreground,
    required this.background,
    required this.icon,
  });

  final Color foreground;
  final Color background;
  final IconData icon;
}
