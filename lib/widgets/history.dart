import 'package:flutter/material.dart';

import '../models/robot_command.dart';
import '../theme.dart';
import 'command_icon.dart';
import 'common.dart';

/// Une ligne d'historique, partagée par les pages Historique et Paramètres.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.command, required this.robotName});

  final RobotCommand command;
  final String robotName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Panel(
        color: isDark ? AppColors.card : AppColors.lightCard,
        child: Row(
          children: [
            CommandIcon(command.direction),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    command.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    robotName,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.muted : AppColors.lightMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(command.time),
          ],
        ),
      ),
    );
  }
}

/// Demande confirmation avant la suppression définitive de l'historique.
Future<bool> confirmClearHistory(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Supprimer l’historique ?'),
      content: const Text(
        'Toutes les commandes de tous les robots seront définitivement supprimées.',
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
  return confirmed ?? false;
}
