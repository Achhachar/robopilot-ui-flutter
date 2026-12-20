import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/robot_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSelect,
    required this.onDrive,
    required this.onSettings,
  });

  final RobotController controller;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDrive;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Image.asset('assets/images/logo.png', width: 90, height: 60),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RoboPilot UI',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('Télécommande de robot mobile', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Paramètres',
              onPressed: onSettings,
              icon: const Icon(Icons.settings),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.smart_toy, color: AppColors.cyan, size: 30),
                  SizedBox(width: 10),
                  Text('Mes robots',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cards = [
                    for (final robot in controller.robots)
                      RobotCard(
                        robot: robot,
                        selected: robot.id == controller.selectedRobotId,
                        onSelect: () => onSelect(robot.id),
                        onDrive: () => onDrive(robot.id),
                      ),
                  ];
                  // Grand écran : cartes côte à côte ; petit écran : empilées.
                  if (constraints.maxWidth >= 700) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 14),
                        Expanded(child: cards[1]),
                      ],
                    );
                  }
                  return Column(
                    children: [cards[0], const SizedBox(height: 14), cards[1]],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
