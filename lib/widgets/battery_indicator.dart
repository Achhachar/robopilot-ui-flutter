import 'package:flutter/material.dart';

class BatteryIndicator extends StatelessWidget {
  final int battery;
  final bool compact;

  const BatteryIndicator({
    super.key,
    required this.battery,
    this.compact = false,
  });

  Color get _color {
    if (battery <= 20) {
      return const Color(0xFFEF4444);
    }
    if (battery <= 50) {
      return const Color(0xFFF59E0B);
    }
    return const Color(0xFF22C55E);
  }

  IconData get _icon {
    if (battery <= 20) {
      return Icons.battery_alert_rounded;
    }
    if (battery <= 50) {
      return Icons.battery_3_bar_rounded;
    }
    if (battery <= 80) {
      return Icons.battery_5_bar_rounded;
    }
    return Icons.battery_full_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 16 : 18, color: _color),
          const SizedBox(width: 4),
          Text(
            '$battery%',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 12 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
