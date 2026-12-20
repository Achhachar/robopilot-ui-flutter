import 'package:flutter/material.dart';
import '../models/robot.dart';
import 'battery_indicator.dart';

class RobotCard extends StatelessWidget {
  final Robot robot;
  final bool isSelected;
  final VoidCallback onPilot;
  final ValueChanged<bool> onConnectionChanged;

  const RobotCard({
    super.key,
    required this.robot,
    required this.isSelected,
    required this.onPilot,
    required this.onConnectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF141E30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF22C55E)
              : const Color(0xFF263449),
          width: isSelected ? 1.8 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Robot ${robot.id} : ${robot.name}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'SÉLECTIONNÉ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _InfoRow(label: 'Identifiant', value: robot.id),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Batterie',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
                BatteryIndicator(battery: robot.battery, compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Connexion simulée',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: robot.isConnected
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      robot.isConnected ? 'Connecté' : 'Déconnecté',
                      style: TextStyle(
                        color: robot.isConnected
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFF87171),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: robot.isConnected,
                      onChanged: onConnectionChanged,
                      activeThumbColor: const Color(0xFF22C55E),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            _InfoRow(
              label: 'Vitesse de départ',
              value: '${robot.speed}% (appliquée : ${robot.effectiveSpeed}%)',
            ),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Mode prudent',
              value: robot.safeMode ? 'Activé (max 40%)' : 'Désactivé',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPilot,
                icon: const Icon(Icons.settings_remote_rounded),
                label: const Text('Piloter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected
                      ? const Color(0xFF38BDF8)
                      : const Color(0xFF1E293B),
                  foregroundColor: isSelected
                      ? const Color(0xFF0B1220)
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8))),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
