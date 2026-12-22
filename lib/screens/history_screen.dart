
import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/history.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
    required this.onClear,
  });

  final RobotController controller;
  final VoidCallback onClear;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // ALL signifie que tous les robots sont affichés.
  String selectedRobotId = 'ALL';

  RobotController get controller => widget.controller;

  Future<void> _clear(BuildContext context) async {
    if (await confirmClearHistory(context)) {
      widget.onClear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final mutedColor =
        isDark ? AppColors.muted : AppColors.lightMuted;

    // Filtrer les commandes selon le robot sélectionné.
    final filteredHistory = controller.history
        .where(
          (command) =>
              selectedRobotId == 'ALL' ||
              command.robotId == selectedRobotId,
        )
        .toList();

    // Trier du plus récent au plus ancien.
    filteredHistory.sort(
      (a, b) => b.timestamp.compareTo(a.timestamp),
    );

    // Vérifier si l'historique complet est vide.
    final allHistoryEmpty = controller.history.isEmpty;

    return Column(
      children: [
        const ScreenHeader(
          title: 'Historique',
          icon: Icons.schedule,
        ),

        Expanded(
          child: allHistoryEmpty
              ? _emptyState(mutedColor)
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    // FILTRE PAR ROBOT
                    _filterSection(),

                    const SizedBox(height: 16),

                    // TITRE ET NOMBRE DE COMMANDES
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Commandes enregistrées',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cyan.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${filteredHistory.length} commande(s)',
                            style: const TextStyle(
                              color: AppColors.cyan,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // LISTE DES COMMANDES
                    if (filteredHistory.isEmpty)
                      _noFilteredCommands(mutedColor)
                    else
                      for (final command in filteredHistory)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: HistoryTile(
                            command: command,
                            robotName: controller
                                .robotById(command.robotId)
                                .name,
                          ),
                        ),
                  ],
                ),
        ),

        // BOUTON DE SUPPRESSION
        Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('clear-history'),
              onPressed: allHistoryEmpty
                  ? null
                  : () => _clear(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer tout l’historique'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // FILTRE PAR ROBOT
  // --------------------------------------------------

  Widget _filterSection() {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final cardColor =
        isDark ? AppColors.card : AppColors.lightCard;

    return Panel(
      color: cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.filter_list,
                color: AppColors.cyan,
              ),
              SizedBox(width: 8),
              Text(
                'Filtrer par robot',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: selectedRobotId,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.smart_toy),
              labelText: 'Sélectionner un robot',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: 'ALL',
                child: Text('Tous les robots'),
              ),

              for (final robot in controller.robots)
                DropdownMenuItem<String>(
                  value: robot.id,
                  child: Text(
                    '${robot.name} (${robot.id})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedRobotId = value;
              });
            },
          ),

          const SizedBox(height: 8),

          const Row(
            children: [
              Icon(
                Icons.arrow_downward,
                size: 16,
                color: AppColors.cyan,
              ),
              SizedBox(width: 5),
              Text(
                'Du plus récent au plus ancien',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // AUCUNE COMMANDE
  // --------------------------------------------------

  Widget _noFilteredCommands(Color mutedColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 65,
            color: mutedColor,
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune commande pour ce robot',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sélectionne un autre robot pour consulter '
            'son historique.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // HISTORIQUE COMPLET VIDE
  // --------------------------------------------------

  Widget _emptyState(Color mutedColor) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 70,
            color: mutedColor,
          ),
          const SizedBox(height: 10),
          const Text(
            'Aucune commande pour le moment',
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Les commandes des robots apparaîtront ici.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
