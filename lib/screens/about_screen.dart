import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// Présentation académique de l'application.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(height: 10),
                    const Text(
                      'RoboPilot UI',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.cyan,
                      ),
                    ),
                    const Text(
                      'Interface de télécommande et de supervision\n'
                      'pour robots mobiles',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              _section(Icons.flag_outlined, 'Présentation générale', const [
                _Entry(
                  'Objectif',
                  'Piloter et superviser plusieurs robots mobiles depuis une '
                      'interface unique, sur mobile ou dans un navigateur.',
                ),
                _Entry(
                  'Problématique',
                  'La téléopération d’un robot exige des commandes fiables, un '
                      'état lisible (connexion, batterie) et une trace des '
                      'actions envoyées.',
                ),
                _Entry(
                  'Utilité en robotique',
                  'Prototype d’interface homme-robot qui applique des règles '
                      'de sécurité : vitesse limitée en mode prudent, arrêt '
                      'd’urgence et arrêt à batterie vide.',
                ),
              ]),
              _section(Icons.checklist, 'Fonctionnalités principales', const [
                _Entry('Gestion des robots', 'Ajout et suppression.'),
                _Entry(
                  'Identification',
                  'Un identifiant et un nom unique par robot.',
                ),
                _Entry(
                  'Pilotage',
                  'Quatre directions, STOP, réglage de la vitesse et mode '
                      'prudent (40 % maximum).',
                ),
                _Entry(
                  'Batterie',
                  'Suivi du niveau (simulé), alerte à 20 % et arrêt à 0 %.',
                ),
                _Entry(
                  'Historique',
                  'Consultation de toutes les commandes et suppression '
                      'après confirmation.',
                ),
                _Entry(
                  'Paramètres',
                  'Nom, broker, port, topic, vitesse de départ et mode '
                      'prudent, sauvegardés localement.',
                ),
              ]),
              _section(Icons.memory, 'Technologies utilisées', const [
                _Entry('Framework', 'Flutter (Material 3).'),
                _Entry('Langage', 'Dart.'),
                _Entry(
                  'Architecture',
                  'Organisation en couches : modèles, état et règles métier, '
                      'services, écrans et widgets réutilisables.',
                ),
                _Entry(
                  'Gestion des états',
                  'setState (StatefulWidget) et une classe RobotController qui '
                      'centralise les données et les règles.',
                ),
                _Entry(
                  'Packages',
                  'mqtt_client (communication) et shared_preferences '
                      '(stockage local).',
                ),
                _Entry(
                  'Communication',
                  'Publication des commandes en JSON via MQTT (QoS 1) : TCP '
                      'sur mobile, WebSocket sur le Web. L’état du robot '
                      '(connexion, batterie) est simulé.',
                ),
              ]),
              _section(Icons.school_outlined, 'Cadre académique', const [
                _Entry(
                  'Projet académique',
                  'Réalisé à l’ENIAD Berkane, filière Robotique et Objets '
                      'Connectés (ROC).',
                ),
                _Entry(
                  'Domaines mobilisés',
                  'Développement mobile multiplateforme, téléopération '
                      'robotique et protocoles IoT.',
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(IconData icon, String title, List<_Entry> entries) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.cyan, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            ...entries,
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.label, this.text);

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: text),
          ],
        ),
        style: const TextStyle(fontSize: 14, height: 1.35),
      ),
    );
  }
}
