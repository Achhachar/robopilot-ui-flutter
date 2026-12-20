import 'package:flutter/material.dart';

import 'screens/about_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/remote_screen.dart';
import 'screens/settings_screen.dart';
import 'state/robot_controller.dart';
import 'state/settings_storage.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = RobotController();
  await SettingsStorage.load(controller);
  runApp(RoboPilotApp(controller: controller));
}

class RoboPilotApp extends StatelessWidget {
  const RoboPilotApp({super.key, required this.controller});

  final RobotController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoboPilot UI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: MainShell(controller: controller),
    );
  }
}

/// Contient les quatre onglets de la barre du bas.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final RobotController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  RobotController get c => widget.controller;

  void _goTo(int tab) => setState(() => _tab = tab);

  Future<void> _drive(String robotId) async {
    setState(() => c.selectRobot(robotId));
    final tab = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => RemoteScreen(controller: c)),
    );
    // Au retour, on rafraîchit les cartes (batterie, mode prudent...).
    if (mounted) setState(() => _tab = tab ?? _tab);
  }

  @override
  Widget build(BuildContext context) {
    final screen = switch (_tab) {
      1 => HistoryScreen(controller: c, onClear: () => setState(c.clearHistory)),
      2 => SettingsScreen(controller: c, onBack: () => _goTo(0)),
      3 => const AboutScreen(),
      _ => HomeScreen(
          controller: c,
          onSelect: (id) => setState(() => c.selectRobot(id)),
          onDrive: _drive,
          onSettings: () => _goTo(2),
        ),
    };

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            // Accueil plus large ; les autres onglets restent lisibles.
            constraints: BoxConstraints(maxWidth: _tab == 0 ? 1000 : 700),
            child: screen,
          ),
        ),
      ),
      bottomNavigationBar: BottomBar(index: _tab, onTap: _goTo),
    );
  }
}
