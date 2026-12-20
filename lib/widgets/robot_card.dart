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
        padding: const EdgeInsets.all(12),
        color: isDark ? AppColors.card : AppColors.lightCard,
        borderColor: selected
            ? AppColors.blue
            : (isDark ? AppColors.border : AppColors.lightBorder),
        glow: selected,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageSize = constraints.maxWidth < 360 ? 76.0 : 108.0;
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Image.asset(
                        robotImage(robot.id),
                        width: imageSize,
                        height: imageSize,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  robot.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (onDelete != null) ...[
                                const SizedBox(width: 4),
                                IconButton(
                                  tooltip: 'Supprimer ce robot',
                                  onPressed: onDelete,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.red,
                                    size: 20,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                              if (selected) ...[
                                const SizedBox(width: 6),
                                const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: AppColors.blue,
                                  child: Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'ID : ${robot.id}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 14, color: status),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    robot.isConnected
                                        ? 'Connecté'
                                        : 'Déconnecté',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: robot.isConnected
                                          ? AppColors.green
                                          : null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 28,
                                  child: Transform.scale(
                                    scale: 0.75,
                                    alignment: Alignment.centerRight,
                                    child: Switch(
                                      value: robot.isConnected,
                                      onChanged: onToggleConnection,
                                      activeThumbColor: AppColors.green,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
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
                          _line(
                            Icons.speed,
                            onSurface,
                            'Vitesse : ${robot.speed} %',
                          ),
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
            );
          },
        ),
      ),
    );
  }

  Widget _line(IconData icon, Color color, String text, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
