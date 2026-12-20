import 'package:flutter/material.dart';
import '../models/robot.dart';
import '../widgets/robot_card.dart';

class HomeScreen extends StatelessWidget {
  final List<Robot> robots;
  final String selectedRobotId;
  final ValueChanged<String> onPilotRobot;
  final void Function(String robotId, bool isConnected) onToggleConnection;

  const HomeScreen({
    super.key,
    required this.robots,
    required this.selectedRobotId,
    required this.onPilotRobot,
    required this.onToggleConnection,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Mes robots',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Simulation locale uniquement — sélectionnez un robot à piloter.',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        ),
        const SizedBox(height: 16),
        ...robots.map(
          (robot) => RobotCard(
            robot: robot,
            isSelected: robot.id == selectedRobotId,
            onPilot: () => onPilotRobot(robot.id),
            onConnectionChanged: (value) =>
                onToggleConnection(robot.id, value),
          ),
        ),
      ],
    );
  }
}
