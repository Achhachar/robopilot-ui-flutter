import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;

    return Column(
      children: [
        const ScreenHeader(title: 'À propos', icon: Icons.info),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Panel(
                child: Column(
                  children: [
                    Image.asset('assets/images/logo.png', height: 100),
                    const SizedBox(height: 14),
                    const Text(
                      'RoboPilot UI',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.cyan,
                      ),
                    ),
                    const Text(
                      'Télécommande intelligente\npour robot mobile',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17),
                    ),
                    const SizedBox(height: 20),
                    Panel(
                      color: cardColor,
                      child: Column(
                        children: [
                          const Text(
                            'Projet académique – ENIAD Berkane',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          _item('Développement : Flutter & Dart'),
                          _item('Filière : Robotique et Objets Connectés'),
                          _item('Simulation locale uniquement'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Innovation • Robotique • Avenir',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: AppColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _item(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(Icons.check_box, size: 18, color: AppColors.green),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
