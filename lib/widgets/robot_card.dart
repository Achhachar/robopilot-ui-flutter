import 'package:flutter/material.dart';

import '../models/robot.dart';
import '../state/robot_controller.dart';
import '../theme.dart';
import 'common.dart';

class RobotCard extends StatelessWidget {
  const RobotCard({
    super.key,
    required this.robot,
    required this.selected,
    required this.onSelect,
    required this.onDrive,
    required this.onToggleConnection,
    this.onDelete,
  });

  final Robot robot;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onDrive;
  final ValueChanged<bool> onToggleConnection;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final status = robot.isConnected ? AppColors.green : AppColors.red;
    final low = robot.battery <= RobotController.lowBattery;

    return GestureDetector(
      onTap: onSelect,
      child: Panel(
        color: isDark ? AppColors.card : AppColors.lightCard,
        borderColor: selected
            ? AppColors.blue
            : (isDark ? AppColors.border : AppColors.lightBorder),
        glow: selected,
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Image.asset(robotImage(robot.id), width: 115, height: 115),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        robot.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('ID : ${robot.id}'),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 18, color: status),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                robot.isConnected ? 'Connecté' : 'Déconnecté',
                                style: TextStyle(
                                  color: robot.isConnected ? AppColors.green : null,
                                ),
                              ),
                            ),
                            Transform.scale(
                              scale: 0.8,
                              child: Switch(
                                value: robot.isConnected,
                                onChanged: onToggleConnection,
                                activeThumbColor: AppColors.green,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _line(
                        low ? Icons.battery_alert : Icons.battery_5_bar,
                        low ? AppColors.red : AppColors.green,
                        '${robot.battery} %',
                      ),
                      _line(Icons.speed, onSurface, 'Vitesse : ${robot.speed} %'),
                      _line(
                        Icons.shield_outlined,
                        onSurface,
                        'Mode prudent : ${robot.safeMode ? 'Oui' : 'Non'}',
                      ),
                      _line(
                        Icons.wifi_tethering,
                        AppColors.cyan,
                        '${robot.broker}:${robot.port}',
                      ),
                    ],
                  ),
                ),
                if (selected || onDelete != null)
                  Column(
                    children: [
                      if (selected)
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.blue,
                          child: Icon(Icons.check, size: 18, color: Colors.white),
                        ),
                      if (onDelete != null) ...[
                        if (selected) const SizedBox(height: 8),
                        IconButton(
                          tooltip: 'Supprimer ce robot',
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.red,
                            size: 22,
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: selected
                  ? FilledButton(
                      onPressed: onDrive,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Piloter'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    )
                  : OutlinedButton(
                      onPressed: onDrive,
                      child: const Text('Piloter'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(IconData icon, Color color, String text, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
