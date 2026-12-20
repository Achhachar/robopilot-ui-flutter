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
  final _broker = TextEditingController();
  final _port = TextEditingController();
  final _topic = TextEditingController();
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
    _broker.dispose();
    _port.dispose();
    _topic.dispose();
    super.dispose();
  }

  void _fill() {
    final robot = c.selectedRobot;
    _name.text = robot.name;
    _broker.text = robot.broker;
    _port.text = '${robot.port}';
    _topic.text = robot.topic;
    _speed = robot.speed;
    _safe = robot.safeMode;
  }

  void _persist(String message) {
    SettingsStorage.save(c.selectedRobot);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      c.saveSettings(
        name: _name.text,
        startSpeed: _speed,
        safe: _safe,
        broker: _broker.text,
        port: int.parse(_port.text.trim()),
        topic: _topic.text,
      );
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

  InputDecoration _fieldDecoration(bool isDark, {IconData? suffix}) {
    return InputDecoration(
      suffixIcon: suffix == null ? null : Icon(suffix),
      filled: true,
      fillColor: isDark ? AppColors.card : AppColors.lightCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                        decoration: _fieldDecoration(isDark, suffix: Icons.edit),
                      ),
                      const SizedBox(height: 18),
                      _title(Icons.dns_outlined, 'Broker MQTT'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _broker,
                        validator: (v) =>
                            RobotController.validateNotEmpty(v, 'Broker MQTT'),
                        decoration: _fieldDecoration(isDark),
                      ),
                      const SizedBox(height: 14),
                      _title(Icons.numbers, 'Port MQTT'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _port,
                        keyboardType: TextInputType.number,
                        validator: RobotController.validatePort,
                        decoration: _fieldDecoration(isDark),
                      ),
                      const SizedBox(height: 14),
                      _title(Icons.topic_outlined, 'Topic MQTT'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _topic,
                        validator: (v) =>
                            RobotController.validateNotEmpty(v, 'Topic MQTT'),
                        decoration: _fieldDecoration(isDark),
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
                              icon: const Icon(Icons.refresh),
                              label: const FittedBox(child: Text('Réinitialiser')),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Panel(
                        color: isDark ? AppColors.card : AppColors.lightCard,
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info, color: AppColors.cyan, size: 32),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Informations\nAndroid : port TCP (ex. 1883). Chrome : port WebSocket (ex. 8083). Les paramètres sont sauvegardés localement.',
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
