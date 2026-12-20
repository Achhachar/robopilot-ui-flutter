import 'package:flutter/material.dart';

import '../theme.dart';

/// Flèche colorée selon la direction.
class CommandIcon extends StatelessWidget {
  const CommandIcon(this.direction, {super.key, this.size = 30, this.color});

  final String direction;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color defaultColor) = switch (direction) {
      'Avancer' => (Icons.arrow_upward, AppColors.green),
      'Reculer' => (Icons.arrow_downward, AppColors.red),
      'Gauche' => (Icons.arrow_back, AppColors.cyan),
      'Droite' => (Icons.arrow_forward, AppColors.cyan),
      _ => (Icons.stop_circle, AppColors.red),
    };
    return Icon(icon, size: size, color: color ?? defaultColor);
  }
}
