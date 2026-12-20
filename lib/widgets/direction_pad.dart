import 'package:flutter/material.dart';

import '../theme.dart';

/// Pavé directionnel avec STOP central.
class DirectionPad extends StatelessWidget {
  const DirectionPad({
    super.key,
    required this.enabled,
    required this.onDirection,
    required this.onStop,
  });

  final bool enabled;
  final ValueChanged<String> onDirection;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 264,
        height: 240,
        child: Stack(
          children: [
            Positioned(top: 0, left: 92, child: _arrow('Avancer', Icons.keyboard_arrow_up)),
            Positioned(bottom: 0, left: 92, child: _arrow('Reculer', Icons.keyboard_arrow_down)),
            Positioned(left: 0, top: 80, child: _arrow('Gauche', Icons.keyboard_arrow_left)),
            Positioned(right: 0, top: 80, child: _arrow('Droite', Icons.keyboard_arrow_right)),
            Positioned(left: 76, top: 64, child: _stopButton()),
          ],
        ),
      ),
    );
  }

  Widget _arrow(String direction, IconData icon) {
    return IconButton(
      key: Key(direction),
      tooltip: direction,
      onPressed: enabled ? () => onDirection(direction) : null,
      icon: Icon(icon, size: 48),
      style: IconButton.styleFrom(
        fixedSize: const Size(80, 80),
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white38,
        backgroundColor: AppColors.card,
        disabledBackgroundColor: AppColors.card.withValues(alpha: 0.5),
        side: BorderSide(color: enabled ? AppColors.blue : Colors.transparent, width: 2),
      ),
    );
  }

  Widget _stopButton() {
    return SizedBox(
      width: 112,
      height: 112,
      child: FilledButton(
        key: const Key('stop'),
        onPressed: onStop,
        style: FilledButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.card,
          disabledForegroundColor: Colors.white38,
          elevation: 8,
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stop, size: 40),
            Text('STOP', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
