import 'package:flutter/material.dart';
import 'data/initial_robots.dart';
import 'models/robot.dart';
import 'models/robot_command.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/remote_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const RoboPilotApp());
}

class RoboPilotApp extends StatelessWidget {
  const RoboPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoboPilot UI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          surface: Color(0xFF141E30),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF0F172A),
          indicatorColor: Color(0xFF1E293B),
        ),
      ),
      home: const RoboPilotShell(),
    );
  }
}

class RoboPilotShell extends StatefulWidget {
  const RoboPilotShell({super.key});

  @override
  State<RoboPilotShell> createState() => _RoboPilotShellState();
}

class _RoboPilotShellState extends State<RoboPilotShell> {
  late List<Robot> _robots;
  String _selectedRobotId = 'R01';
  bool _isStopped = false;
  final List<RobotCommand> _history = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _robots = createInitialRobots();
  }

  Robot get _selectedRobot {
    return _robots.firstWhere((robot) => robot.id == _selectedRobotId);
  }

  RobotCommand? get _lastCommand {
    return _history.isEmpty ? null : _history.first;
  }

  void _updateRobot(String robotId, Robot Function(Robot) updater) {
    final index = _robots.indexWhere((robot) => robot.id == robotId);
    if (index == -1) {
      return;
    }
    _robots[index] = updater(_robots[index]);
  }

  void _recordCommand(
    String direction,
    int appliedSpeed, {
    bool drainBattery = false,
  }) {
    final robot = _selectedRobot;
    final command = RobotCommand(
      robotId: robot.id,
      direction: direction,
      speed: appliedSpeed,
      timestamp: DateTime.now(),
    );

    _history.insert(0, command);
    if (_history.length > 10) {
      _history.removeRange(10, _history.length);
    }

    if (drainBattery && robot.battery > 0) {
      _updateRobot(
        robot.id,
        (current) => current.copyWith(battery: current.battery - 1),
      );
    }
  }

  void _handlePilotRobot(String robotId) {
    setState(() {
      _selectedRobotId = robotId;
      _isStopped = false;
      _currentIndex = 1;
    });
  }

  void _handleToggleConnection(String robotId, bool isConnected) {
    setState(() {
      _updateRobot(
        robotId,
        (current) => current.copyWith(isConnected: isConnected),
      );
    });
  }

  void _handleDirection(String direction) {
    final robot = _selectedRobot;
    if (!robot.isConnected || _isStopped || robot.battery <= 0) {
      return;
    }
    setState(() {
      _recordCommand(direction, robot.effectiveSpeed, drainBattery: true);
    });
  }

  void _handleStop() {
    final robot = _selectedRobot;
    if (!robot.isConnected) {
      return;
    }
    setState(() {
      _isStopped = true;
      _recordCommand('STOP', 0);
    });
  }

  void _handleResume() {
    setState(() {
      _isStopped = false;
    });
  }

  void _handleSpeedChanged(int speed) {
    setState(() {
      _updateRobot(
        _selectedRobotId,
        (current) => current.copyWith(speed: speed.clamp(0, 100)),
      );
    });
  }

  void _handleSafeModeChanged(bool safeMode) {
    setState(() {
      _updateRobot(
        _selectedRobotId,
        (current) => current.copyWith(safeMode: safeMode),
      );
    });
  }

  void _handleSaveSettings({
    required String name,
    required int speed,
    required bool safeMode,
    required bool isConnected,
  }) {
    setState(() {
      _updateRobot(
        _selectedRobotId,
        (current) => current.copyWith(
          name: name,
          speed: speed.clamp(0, 100),
          safeMode: safeMode,
          isConnected: isConnected,
        ),
      );
    });
  }

  void _handleResetSettings() {
    setState(() {
      final defaults = getDefaultRobotById(_selectedRobotId);
      _updateRobot(_selectedRobotId, (_) => defaults);
      _isStopped = false;
    });
  }

  void _handleClearHistory() {
    setState(() {
      _history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final robot = _selectedRobot;

    final Widget currentScreen = switch (_currentIndex) {
      0 => HomeScreen(
          robots: _robots,
          selectedRobotId: _selectedRobotId,
          onPilotRobot: _handlePilotRobot,
          onToggleConnection: _handleToggleConnection,
        ),
      1 => RemoteScreen(
          robot: robot,
          isStopped: _isStopped,
          lastCommand: _lastCommand,
          history: _history,
          onDirection: _handleDirection,
          onStop: _handleStop,
          onResume: _handleResume,
          onSpeedChanged: _handleSpeedChanged,
          onSafeModeChanged: _handleSafeModeChanged,
          onConnectionChanged: (value) =>
              _handleToggleConnection(robot.id, value),
        ),
      2 => SettingsScreen(
          robot: robot,
          onSave: _handleSaveSettings,
          onReset: _handleResetSettings,
        ),
      _ => HistoryScreen(
          history: _history,
          onClearHistory: _handleClearHistory,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RoboPilot UI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${robot.id} • ${robot.name}',
                style: const TextStyle(
                  color: Color(0xFF38BDF8),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: currentScreen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_remote_outlined),
            selectedIcon: Icon(Icons.settings_remote_rounded),
            label: 'Télécommande',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Paramètres',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Historique',
          ),
        ],
      ),
    );
  }
}
