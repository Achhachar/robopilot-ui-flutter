import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../state/settings_storage.dart';
import '../theme.dart';
import '../widgets/command_icon.dart';
import '../widgets/common.dart';
import '../widgets/direction_pad.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({super.key, required this.controller});

  final RobotController controller;

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  RobotController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    final robot = c.selectedRobot;

    return Scaffold(
      bottomNavigationBar: BottomBar(
        index: 0,
        onTap: (i) => Navigator.pop(context, i),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: [
                ScreenHeader(
                  title: 'Télécommande',
                  onBack: () => Navigator.pop(context),
                  trailing: IconButton(
                    key: const Key('connection'),
                    tooltip: 'Simuler connexion / déconnexion',
                    onPressed: () => setState(c.toggleConnection),
                    icon: Icon(
                      Icons.circle,
                      color: robot.isConnected ? AppColors.green : AppColors.red,
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => ListView(
                      padding: const EdgeInsets.all(14),
                      children: _content(constraints.maxWidth >= 700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(bool wide) {
    if (!c.selectedRobot.isConnected) {
      return [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _disconnected(),
            ),
          ),
        ),
      ];
    }
    if (!wide) {
      return [..._controls(), const SizedBox(height: 10), ..._log()];
    }
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _controls(),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(child: Column(children: _log())),
        ],
      ),
    ];
  }

  List<Widget> _controls() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final mutedColor = isDark ? AppColors.muted : AppColors.lightMuted;
    final robot = c.selectedRobot;
    final low = robot.battery <= RobotController.lowBattery;

    return [
      Text(
        robot.name,
        textAlign: TextAlign.center,
        style: TextStyle(color: mutedColor),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Panel(
              color: cardColor,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Icon(
                      low ? Icons.battery_alert : Icons.battery_5_bar,
                      color: low ? AppColors.red : AppColors.green,
                      size: 32,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Batterie : ${robot.battery} %')),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Panel(
              color: cardColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.cyan),
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Text('Mode prudent', style: TextStyle(fontSize: 13)),
                    ),
                    Switch(
                      value: c.safeMode,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (v) {
                        setState(() => c.setSafeMode(v));
                        SettingsStorage.save(robot);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      if (low) ...[
        const SizedBox(height: 10),
        const Text(
          'Attention : batterie faible (20 % ou moins)',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.orangeAccent),
        ),
      ],
      const SizedBox(height: 16),
      DirectionPad(
        enabled: c.canMove,
        onDirection: (d) => setState(() => c.move(d)),
        onStop: c.canMove ? () => setState(c.stop) : null,
      ),
      if (c.isStopped) ...[
        const SizedBox(height: 12),
        const Text('État : Arrêt', textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Center(
          child: FilledButton.icon(
            onPressed: () => setState(c.resume),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Reprendre'),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Text(
        'Vitesse : ${c.speed} %',
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
      ),
      Slider(
        value: c.speed.toDouble(),
        max: 100,
        onChanged: (v) => setState(() => c.setSpeed(v.round())),
      ),
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('0 %'), Text('100 %')],
      ),
      if (c.safeMode)
        Text(
          'Mode prudent : vitesse limitée à 40 %',
          style: TextStyle(fontSize: 12, color: mutedColor),
        ),
    ];
  }

  List<Widget> _log() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final last = c.lastCommand;
    final commands = c.selectedHistory;

    return [
      Panel(
        color: const Color(0xFF34589C),
        borderColor: const Color(0xFF34589C),
        child: Row(
          children: [
            if (last != null) ...[
              CommandIcon(last.direction, color: Colors.white),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dernière commande :',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    last == null
                        ? 'Aucune commande'
                        : last.isStop
                            ? 'STOP • ${last.time}'
                            : '${last.direction} à ${last.speed} % • ${last.time}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Panel(
        color: cardColor,
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.schedule),
                SizedBox(width: 8),
                Text(
                  '10 dernières commandes :',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (commands.isEmpty) const Text('Aucune commande'),
            for (var i = 0; i < commands.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(width: 30, child: Text('${i + 1}.')),
                    Expanded(child: Text(commands[i].label)),
                    Text(commands[i].shortTime),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _disconnected() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final robot = c.selectedRobot;

    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.circle, color: AppColors.red, size: 14),
          const SizedBox(width: 8),
          Flexible(child: Text('${robot.name} – Déconnecté')),
        ],
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              robot.id == 'R02' ? 'assets/images/rover_off.png' : robotImage(robot.id),
              height: 110,
            ),
            const Positioned(
              right: 50,
              top: 0,
              child: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.red,
                child: Icon(Icons.wifi_off, color: Colors.white, size: 30),
              ),
            ),
          ],
        ),
      ),
      const Panel(
        color: AppColors.red,
        borderColor: Colors.redAccent,
        child: Row(
          children: [
            Icon(Icons.warning_rounded, size: 44, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  Text(
                    'Robot déconnecté !',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Les commandes sont désactivées jusqu’à reconnexion.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      DirectionPad(enabled: false, onDirection: (_) {}, onStop: null),
      const SizedBox(height: 14),
      Panel(
        color: cardColor,
        child: const Text(
          'Veuillez vérifier la connexion du robot.',
          textAlign: TextAlign.center,
        ),
      ),
      TextButton.icon(
        onPressed: () => setState(c.toggleConnection),
        icon: const Icon(Icons.wifi),
        label: const Text('Simuler la reconnexion'),
      ),
    ];
  }
}
