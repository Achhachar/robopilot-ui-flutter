import 'package:flutter/material.dart';
import '../models/robot.dart';

class SettingsScreen extends StatefulWidget {
  final Robot robot;
  final void Function({
    required String name,
    required int speed,
    required bool safeMode,
    required bool isConnected,
  }) onSave;
  final VoidCallback onReset;

  const SettingsScreen({
    super.key,
    required this.robot,
    required this.onSave,
    required this.onReset,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late int _speed;
  late bool _safeMode;
  late bool _isConnected;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.robot.name);
    _speed = widget.robot.speed;
    _safeMode = widget.robot.safeMode;
    _isConnected = widget.robot.isConnected;
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.robot != widget.robot) {
      _nameController.text = widget.robot.name;
      _speed = widget.robot.speed;
      _safeMode = widget.robot.safeMode;
      _isConnected = widget.robot.isConnected;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(
        name: _nameController.text.trim(),
        speed: _speed,
        safeMode: _safeMode,
        isConnected: _isConnected,
      );
      setState(() {
        _statusMessage = 'Réglages enregistrés localement.';
      });
    }
  }

  void _reset() {
    widget.onReset();
    setState(() {
      _statusMessage = 'Réglages réinitialisés aux valeurs par défaut.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Paramètres du robot',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Configuration locale de ${widget.robot.name} (${widget.robot.id})',
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF141E30),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF263449)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nom du robot',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Ex : LIMO Mini',
                    hintStyle: const TextStyle(color: Color(0xFF64748B)),
                    filled: true,
                    fillColor: const Color(0xFF0F172A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Le nom du robot ne peut pas être vide.';
                    }
                    if (trimmed.length < 3) {
                      return 'Le nom doit contenir au moins 3 caractères.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Vitesse de départ',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$_speed%',
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _speed.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '$_speed%',
                  activeColor: const Color(0xFF38BDF8),
                  onChanged: (value) {
                    setState(() {
                      _speed = value.round();
                      _statusMessage = null;
                    });
                  },
                ),
                const Divider(color: Color(0xFF263449), height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Mode prudent',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: const Text(
                    'Plafonne la vitesse appliquée à 40%',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                  value: _safeMode,
                  activeThumbColor: const Color(0xFF38BDF8),
                  onChanged: (value) {
                    setState(() {
                      _safeMode = value;
                      _statusMessage = null;
                    });
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Connexion simulée',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    _isConnected ? 'État : Connecté' : 'État : Déconnecté',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                  value: _isConnected,
                  activeThumbColor: const Color(0xFF22C55E),
                  onChanged: (value) {
                    setState(() {
                      _isConnected = value;
                      _statusMessage = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Enregistrer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF0B1220),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Réinitialiser les réglages'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF87171),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF4ADE80),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _statusMessage!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
