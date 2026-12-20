import 'package:flutter/material.dart';
import '../models/robot_command.dart';

class CommandTile extends StatelessWidget {
  final RobotCommand command;
  final int index;

  const CommandTile({
    super.key,
    required this.command,
    required this.index,
  });

  IconData get _directionIcon {
    switch (command.direction) {
      case 'Avancer':
        return Icons.arrow_upward_rounded;
      case 'Reculer':
        return Icons.arrow_downward_rounded;
      case 'Gauche':
        return Icons.arrow_back_rounded;
      case 'Droite':
        return Icons.arrow_forward_rounded;
      case 'STOP':
        return Icons.stop_rounded;
      default:
        return Icons.sensors_rounded;
    }
  }

  Color get _accentColor {
    if (command.direction == 'STOP') {
      return const Color(0xFFEF4444);
    }
    return const Color(0xFF38BDF8);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF141E30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF263449)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_directionIcon, color: _accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$index. ${command.direction.toUpperCase()} • ${command.speed}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Robot ${command.robotId} • ${command.formattedTime}',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
