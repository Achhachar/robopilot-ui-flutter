import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/command_icon.dart';
import '../widgets/common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller, required this.onClear});

  final RobotController controller;
  final VoidCallback onClear;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer l’historique ?'),
        content: const Text('Toutes les commandes seront supprimées.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
    if (confirmed == true) onClear();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final mutedColor = isDark ? AppColors.muted : AppColors.lightMuted;
    final history = controller.history;
    final clear = history.isEmpty ? null : () => _confirmClear(context);

    return Column(
      children: [
        ScreenHeader(
          title: 'Historique',
          icon: Icons.schedule,
          trailing: IconButton(
            tooltip: 'Effacer',
            onPressed: clear,
            icon: const Icon(Icons.delete, color: AppColors.cyan),
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_toggle_off, size: 70, color: mutedColor),
                      const SizedBox(height: 10),
                      const Text('Aucune commande pour le moment'),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    for (final command in history)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Panel(
                          color: cardColor,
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
                                      controller.robotById(command.robotId).name,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(command.time),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: clear,
              icon: const Icon(Icons.delete),
              label: const Text('Effacer l\'historique'),
            ),
          ),
        ),
      ],
    );
  }
}
