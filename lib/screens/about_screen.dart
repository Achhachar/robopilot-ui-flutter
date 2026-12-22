import 'package:flutter/material.dart';

import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        const ScreenHeader(title: 'À propos'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 64, height: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RoboPilot UI',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Interface de télécommande et de supervision pour robots mobiles',
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _section(context, 'Présentation générale', const [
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
              _section(context, 'Fonctionnalités principales', const [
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
              _section(context, 'Technologies utilisées', const [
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
              _section(context, 'Cadre académique', const [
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

  Widget _section(
    BuildContext context,
    String title,
    List<_Entry> entries,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const Divider(height: 16),
              entries[i],
            ],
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
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}