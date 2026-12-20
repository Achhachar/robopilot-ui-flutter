import 'package:flutter/material.dart';
import '../models/robot.dart';
import '../models/robot_command.dart';
import '../widgets/battery_indicator.dart';
import '../widgets/directional_pad.dart';

class RemoteScreen extends StatelessWidget {
  final Robot robot;
  final bool isStopped;
  final RobotCommand? lastCommand;
  final List<RobotCommand> history;
  final ValueChanged<String> onDirection;
  final VoidCallback onStop;
  final VoidCallback onResume;
  final ValueChanged<int> onSpeedChanged;
  final ValueChanged<bool> onSafeModeChanged;
  final ValueChanged<bool> onConnectionChanged;

  const RemoteScreen({
    super.key,
    required this.robot,
    required this.isStopped,
    required this.lastCommand,
    required this.history,
    required this.onDirection,
    required this.onStop,
    required this.onResume,
    required this.onSpeedChanged,
    required this.onSafeModeChanged,
    required this.onConnectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool canDrive = robot.isConnected && !isStopped && robot.battery > 0;
    final bool isClamped = robot.safeMode && robot.speed > 40;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${robot.id} • ${robot.name}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    robot.isConnected
                        ? 'Connexion simulée : Connecté'
                        : 'Connexion simulée : Déconnecté',
                    style: TextStyle(
                      fontSize: 13,
                      color: robot.isConnected
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFF87171),
                    ),
                  ),
                ],
              ),
            ),
            BatteryIndicator(battery: robot.battery),
          ],
        ),
        const SizedBox(height: 12),
        if (!robot.isConnected)
          _StatusBanner(
            color: const Color(0xFFEF4444),
            icon: Icons.link_off_rounded,
            message:
                'Robot déconnecté : toutes les commandes directionnelles sont désactivées (simulation locale).',
            trailing: TextButton(
              onPressed: () => onConnectionChanged(true),
              child: const Text('Reconnecter'),
            ),
          ),
        if (robot.isConnected && isStopped)
          _StatusBanner(
            color: const Color(0xFFF59E0B),
            icon: Icons.pause_circle_filled_rounded,
            message:
                'État Arrêt actif : les directions sont verrouillées jusqu\'à l\'appui sur Reprendre.',
          ),
        if (robot.battery <= 20)
          _StatusBanner(
            color: const Color(0xFFEF4444),
            icon: Icons.battery_alert_rounded,
            message: robot.battery == 0
                ? 'Batterie épuisée (0%) : réinitialisez le robot dans Paramètres.'
                : 'Avertissement batterie faible : ${robot.battery}% restants.',
          ),
        const SizedBox(height: 12),
        Center(
          child: DirectionalPad(
            canDrive: canDrive,
            isConnected: robot.isConnected,
            isStopped: isStopped,
            onDirectionPressed: onDirection,
            onStopPressed: onStop,
            onResumePressed: onResume,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF141E30),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF263449)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vitesse demandée : ${robot.speed}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Appliquée : ${robot.effectiveSpeed}%',
                    style: TextStyle(
                      color: isClamped
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF38BDF8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Slider(
                value: robot.speed.toDouble(),
                min: 0,
                max: 100,
                divisions: 20,
                label: '${robot.speed}%',
                activeColor: const Color(0xFF38BDF8),
                onChanged: (value) => onSpeedChanged(value.round()),
              ),
              if (robot.safeMode)
                const Text(
                  'Mode prudent actif : vitesse réellement appliquée plafonnée à 40%.',
                  style: TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 12,
                  ),
                ),
              const Divider(color: Color(0xFF263449), height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Mode prudent',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                subtitle: const Text(
                  'Limite la vitesse autorisée à 40%',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
                value: robot.safeMode,
                activeThumbColor: const Color(0xFF38BDF8),
                onChanged: onSafeModeChanged,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF141E30),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF263449)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dernière commande (simulation locale)',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                lastCommand == null
                    ? 'Aucune commande enregistrée'
                    : '${lastCommand!.direction.toUpperCase()} à ${lastCommand!.speed}% (${lastCommand!.formattedTime})',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Dernières commandes (${history.length}/10)',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        if (history.isEmpty)
          const Text(
            'Le journal est vide pour le moment.',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          )
        else
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cmd = history[index];
                return Container(
                  width: 118,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141E30),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF263449)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        cmd.direction.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cmd.direction == 'STOP'
                              ? const Color(0xFFF87171)
                              : const Color(0xFF38BDF8),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${cmd.speed}% • ${cmd.robotId}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cmd.formattedTime,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String message;
  final Widget? trailing;

  const _StatusBanner({
    required this.color,
    required this.icon,
    required this.message,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
