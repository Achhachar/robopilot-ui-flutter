import 'package:flutter/material.dart';

import '../theme.dart';

/// Bloc arrondi bleu nuit utilisé sur tous les écrans.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = AppColors.panel,
    this.borderColor = AppColors.border,
    this.glow = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color borderColor;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: glow ? 2 : 1),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: borderColor.withValues(alpha: 0.6),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// En-tête : retour facultatif, icône, titre et action à droite.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.icon,
    this.onBack,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: onBack == null
                ? null
                : IconButton(
                    tooltip: 'Retour',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.cyan, size: 32),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 48, child: trailing),
        ],
      ),
    );
  }
}

/// Barre de navigation du bas.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: index,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.background,
      selectedItemColor: AppColors.cyan,
      unselectedItemColor: AppColors.muted,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Historique'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Paramètres'),
        BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'À propos'),
      ],
    );
  }
}

String robotImage(String id) =>
    id == 'R01' ? 'assets/images/limo.png' : 'assets/images/rover.png';
