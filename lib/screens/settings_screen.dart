import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../state/settings_storage.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller, required this.onBack});

  final RobotController controller;
  final VoidCallback onBack;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late int _speed;
  late bool _safe;

  RobotController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Copie les réglages du robot sélectionné dans le formulaire.
  void _fill() {
    _name.text = c.selectedRobot.name;
    _speed = c.selectedRobot.speed;
    _safe = c.selectedRobot.safeMode;
  }

  void _persist(String message) {
    SettingsStorage.save(c.selectedRobot);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      c.saveSettings(name: _name.text, startSpeed: _speed, safe: _safe);
      _fill();
    });
    _persist('Paramètres enregistrés');
  }

  void _reset() {
    setState(() {
      c.resetSettings();
      _fill();
    });
    _formKey.currentState!.validate();
    _persist('Réglages réinitialisés');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScreenHeader(title: 'Paramètres', icon: Icons.settings, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Panel(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _title(Icons.smart_toy_outlined, 'Nom du robot (${c.selectedRobotId})'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _name,
                        validator: RobotController.validateName,
                        decoration: InputDecoration(
                          suffixIcon: const Icon(Icons.edit),
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(child: _title(Icons.speed, 'Vitesse de départ')),
                          Chip(label: Text('$_speed %')),
                        ],
                      ),
                      Slider(
                        value: _speed.toDouble(),
                        max: 100,
                        onChanged: (v) => setState(
                          () => _speed = RobotController.limitSpeed(v.round(), _safe),
                        ),
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [Text('0 %'), Text('100 %')],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(Icons.shield_outlined, color: AppColors.cyan, size: 34),
                        title: const Text('Mode prudent', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Limite la vitesse à 40 %'),
                        value: _safe,
                        onChanged: (v) => setState(() {
                          _safe = v;
                          _speed = RobotController.limitSpeed(_speed, v);
                        }),
                      ),
                      const Divider(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _save,
                              icon: const Icon(Icons.check),
                              label: const Text('Enregistrer'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _reset,
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                              icon: const Icon(Icons.refresh),
                              label: const FittedBox(child: Text('Réinitialiser')),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Panel(
                        color: AppColors.card,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info, color: AppColors.cyan, size: 32),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Informations\nLes paramètres sont sauvegardés localement sur votre appareil.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _title(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.cyan, size: 30),
        const SizedBox(width: 10),
        Flexible(child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }
}
