import 'package:flutter/material.dart';

import '../models/robot.dart';
import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/robot_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.isDark,
    required this.onSelect,
    required this.onDrive,
    required this.onToggleTheme,
    required this.onToggleConnection,
    required this.onAddRobot,
    required this.onDeleteRobot,
  });

  final RobotController controller;
  final bool isDark;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDrive;
  final VoidCallback onToggleTheme;
  final void Function(String id, bool isConnected) onToggleConnection;
  final void Function({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) onAddRobot;
  final ValueChanged<String> onDeleteRobot;

  Future<void> _showAddDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nextId = controller.nextRobotId();
    final nameCtrl = TextEditingController();
    final brokerCtrl = TextEditingController(text: Robot.defaultBroker);
    final portCtrl = TextEditingController(text: '${Robot.defaultPort}');
    final topicCtrl = TextEditingController(text: 'robopilot/$nextId/cmd');
    var speed = 30;
    var safe = true;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Nouveau robot ($nextId)'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    validator: controller.validateRobotName,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'Nom du robot',
                      errorMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: brokerCtrl,
                    validator: (v) =>
                        RobotController.validateNotEmpty(v, 'Broker MQTT'),
                    decoration: const InputDecoration(labelText: 'Broker MQTT'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: portCtrl,
                    keyboardType: TextInputType.number,
                    validator: RobotController.validatePort,
                    decoration: const InputDecoration(labelText: 'Port MQTT'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: topicCtrl,
                    validator: (v) =>
                        RobotController.validateNotEmpty(v, 'Topic MQTT'),
                    decoration: const InputDecoration(labelText: 'Topic MQTT'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Vitesse de départ'),
                      Text('$speed %'),
                    ],
                  ),
                  Slider(
                    value: speed.toDouble(),
                    max: 100,
                    onChanged: (v) => setDialogState(
                      () => speed = RobotController.limitSpeed(v.round(), safe),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mode prudent (max 40 %)'),
                    value: safe,
                    onChanged: (v) => setDialogState(() {
                      safe = v;
                      speed = RobotController.limitSpeed(speed, v);
                    }),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                onAddRobot(
                  name: nameCtrl.text,
                  startSpeed: speed,
                  safe: safe,
                  broker: brokerCtrl.text,
                  port: int.parse(portCtrl.text.trim()),
                  topic: topicCtrl.text,
                );
                Navigator.pop(context);
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Robot robot) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer ${robot.name} ?'),
        content: Text(
          'Le robot ${robot.id} et son historique de commandes seront supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDeleteRobot(robot.id);
  }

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
                  Text(
                    'RoboPilot UI',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Télécommande de robot mobile',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isDark ? 'Mode clair' : 'Mode sombre',
              onPressed: onToggleTheme,
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.smart_toy, color: AppColors.cyan, size: 30),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Mes robots',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showAddDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Ajouter'),
                  ),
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
                        onToggleConnection: (value) =>
                            onToggleConnection(robot.id, value),
                        onDelete: controller.canDelete(robot.id)
                            ? () => _confirmDelete(context, robot)
                            : null,
                      ),
                  ];
                  if (constraints.maxWidth >= 700) {
                    final itemWidth = (constraints.maxWidth - 14) / 2;
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final card in cards)
                          SizedBox(width: itemWidth, child: card),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        cards[i],
                      ],
                    ],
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
