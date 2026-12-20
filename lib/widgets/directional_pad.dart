import 'package:flutter/material.dart';

class DirectionalPad extends StatelessWidget {
  final bool canDrive;
  final bool isConnected;
  final bool isStopped;
  final ValueChanged<String> onDirectionPressed;
  final VoidCallback onStopPressed;
  final VoidCallback onResumePressed;

  const DirectionalPad({
    super.key,
    required this.canDrive,
    required this.isConnected,
    required this.isStopped,
    required this.onDirectionPressed,
    required this.onStopPressed,
    required this.onResumePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DirectionButton(
          label: 'AVANCER',
          icon: Icons.keyboard_arrow_up_rounded,
          enabled: canDrive,
          onPressed: () => onDirectionPressed('Avancer'),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DirectionButton(
              label: 'GAUCHE',
              icon: Icons.keyboard_arrow_left_rounded,
              enabled: canDrive,
              onPressed: () => onDirectionPressed('Gauche'),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 108,
              height: 74,
              child: ElevatedButton(
                onPressed: !isConnected
                    ? null
                    : (isStopped ? onResumePressed : onStopPressed),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isStopped
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFDC2626),
                  disabledBackgroundColor: const Color(0xFF334155),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isStopped
                          ? Icons.play_arrow_rounded
                          : Icons.stop_circle_outlined,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isStopped ? 'REPRENDRE' : 'STOP',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            _DirectionButton(
              label: 'DROITE',
              icon: Icons.keyboard_arrow_right_rounded,
              enabled: canDrive,
              onPressed: () => onDirectionPressed('Droite'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _DirectionButton(
          label: 'RECULER',
          icon: Icons.keyboard_arrow_down_rounded,
          enabled: canDrive,
          onPressed: () => onDirectionPressed('Reculer'),
        ),
      ],
    );
  }
}

class _DirectionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  const _DirectionButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 102,
      height: 74,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E293B),
          disabledBackgroundColor: const Color(0xFF131C2B),
          foregroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFF475569),
          side: BorderSide(
            color: enabled
                ? const Color(0xFF38BDF8).withValues(alpha: 0.45)
                : const Color(0xFF1E293B),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
