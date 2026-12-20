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
  });

  final Robot robot;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onDrive;

  @override
  Widget build(BuildContext context) {
    final status = robot.isConnected ? AppColors.green : AppColors.red;
    final low = robot.battery <= RobotController.lowBattery;

    return GestureDetector(
      onTap: onSelect,
      child: Panel(
        color: AppColors.card,
        borderColor: selected ? AppColors.blue : AppColors.border,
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
                      _line(
                        Icons.circle,
                        status,
                        robot.isConnected ? 'Connecté' : 'Déconnecté',
                        textColor: robot.isConnected ? AppColors.green : null,
                      ),
                      _line(
                        low ? Icons.battery_alert : Icons.battery_5_bar,
                        low ? AppColors.red : AppColors.green,
                        '${robot.battery} %',
                      ),
                      _line(Icons.speed, Colors.white, 'Vitesse : ${robot.speed} %'),
                      _line(
                        Icons.shield_outlined,
                        Colors.white,
                        'Mode prudent : ${robot.safeMode ? 'Oui' : 'Non'}',
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.blue,
                    child: Icon(Icons.check, size: 18, color: Colors.white),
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
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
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
          Expanded(child: Text(text, style: TextStyle(color: textColor))),
        ],
      ),
    );
  }
}
