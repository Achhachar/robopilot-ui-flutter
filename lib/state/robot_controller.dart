import '../models/robot.dart';
import '../models/robot_command.dart';

/// État local de l'application et règles de fonctionnement.
/// Les écrans appellent ces méthodes à l'intérieur de setState().
class RobotController {
  RobotController({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    speed = selectedRobot.speed;
    safeMode = selectedRobot.safeMode;
  }

  static const int maxHistory = 10;
  static const int safeLimit = 40;
  static const int lowBattery = 20;

  final DateTime Function() _clock;

  final List<Robot> robots = [
    defaultRobot('R01'),
    defaultRobot('R02'),
  ];

  /// Données initiales du cahier des charges.
  static Robot defaultRobot(String id) => id == 'R01'
      ? Robot(
          id: 'R01',
          name: 'LIMO Mini',
          battery: 85,
          isConnected: true,
          speed: 30,
          safeMode: true,
        )
      : Robot(
          id: 'R02',
          name: 'Rover Test',
          battery: 55,
          isConnected: false,
          speed: 20,
          safeMode: false,
        );

  String selectedRobotId = 'R01';
  bool isStopped = false;
  late int speed;
  late bool safeMode;

  /// Journal : de la commande la plus récente à la plus ancienne.
  final List<RobotCommand> history = [];

  Robot robotById(String id) => robots.firstWhere((r) => r.id == id);
  Robot get selectedRobot => robotById(selectedRobotId);

  List<RobotCommand> get selectedHistory =>
      history.where((c) => c.robotId == selectedRobotId).toList();

  RobotCommand? get lastCommand =>
      selectedHistory.isEmpty ? null : selectedHistory.first;

  bool get canMove => selectedRobot.isConnected && !isStopped;

  /// Ramène la vitesse dans [0, 100], et à 40 maximum en mode prudent.
  static int limitSpeed(int value, bool safe) =>
      value.clamp(0, safe ? safeLimit : 100);

  void selectRobot(String id) {
    if (id == selectedRobotId) return;
    selectedRobotId = id;
    isStopped = false;
    safeMode = selectedRobot.safeMode;
    speed = limitSpeed(selectedRobot.speed, safeMode);
  }

  void setSpeed(int value) => speed = limitSpeed(value, safeMode);

  void setSafeMode(bool value) {
    safeMode = value;
    selectedRobot.safeMode = value;
    speed = limitSpeed(speed, value);
    selectedRobot.speed = limitSpeed(selectedRobot.speed, value);
  }

  /// Retourne false si la commande est refusée (STOP ou déconnecté).
  bool move(String direction) {
    if (!canMove) return false;
    _record(direction, speed);
    // Extension facultative : la batterie baisse de 1 % par commande valide.
    selectedRobot.battery = (selectedRobot.battery - 1).clamp(0, 100);
    return true;
  }

  void stop() {
    if (!canMove) return;
    isStopped = true;
    _record('STOP', 0);
  }

  void resume() => isStopped = false;

  void toggleConnection() =>
      selectedRobot.isConnected = !selectedRobot.isConnected;

  void saveSettings({
    required String name,
    required int startSpeed,
    required bool safe,
  }) {
    selectedRobot
      ..name = name.trim()
      ..speed = limitSpeed(startSpeed, safe)
      ..safeMode = safe;
    safeMode = safe;
    speed = selectedRobot.speed;
  }

  void resetSettings() {
    final initial = defaultRobot(selectedRobotId);
    saveSettings(
      name: initial.name,
      startSpeed: initial.speed,
      safe: initial.safeMode,
    );
  }

  void clearHistory() => history.clear();

  /// Validation du nom : non vide, au moins 3 caractères.
  static String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Le nom est obligatoire';
    if (name.length < 3) return 'Au moins 3 caractères';
    return null;
  }

  void _record(String direction, int commandSpeed) {
    history.insert(
      0,
      RobotCommand(
        robotId: selectedRobotId,
        direction: direction,
        speed: commandSpeed,
        timestamp: _clock(),
      ),
    );
    if (history.length > maxHistory) history.removeLast();
  }
}
