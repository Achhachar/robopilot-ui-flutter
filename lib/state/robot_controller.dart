import '../models/robot.dart';
import '../models/robot_command.dart';
import '../services/mqtt_service.dart';

class RobotController {
  RobotController({DateTime Function()? clock, MqttService? mqtt})
      : _clock = clock ?? DateTime.now,
        _mqtt = mqtt ?? MqttService() {
    speed = selectedRobot.speed;
    safeMode = selectedRobot.safeMode;
  }

  static const int maxHistory = 10;
  static const int safeLimit = 40;
  static const int lowBattery = 20;

  final DateTime Function() _clock;
  final MqttService _mqtt;

  final List<Robot> robots = [
    defaultRobot('R01'),
    defaultRobot('R02'),
  ];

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

  final List<RobotCommand> history = [];

  Robot robotById(String id) => robots.firstWhere((r) => r.id == id);
  Robot get selectedRobot => robotById(selectedRobotId);

  List<RobotCommand> get selectedHistory =>
      history.where((c) => c.robotId == selectedRobotId).toList();

  RobotCommand? get lastCommand =>
      selectedHistory.isEmpty ? null : selectedHistory.first;

  bool get canMove => selectedRobot.isConnected && !isStopped;

  static int limitSpeed(int value, bool safe) =>
      value.clamp(0, safe ? safeLimit : 100);

  String nextRobotId() {
    var index = robots.length + 1;
    while (robots.any((r) => r.id == 'R${index.toString().padLeft(2, '0')}')) {
      index++;
    }
    return 'R${index.toString().padLeft(2, '0')}';
  }

  Robot addRobot({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    final id = nextRobotId();
    final robot = Robot(
      id: id,
      name: name.trim(),
      battery: 100,
      isConnected: true,
      speed: limitSpeed(startSpeed, safe),
      safeMode: safe,
      broker: broker.trim().isEmpty ? Robot.defaultBroker : broker.trim(),
      port: port,
      topic: topic.trim().isEmpty ? 'robopilot/$id/cmd' : topic.trim(),
    );
    robots.add(robot);
    return robot;
  }
  
  bool canDelete(String id) => id != 'R01' && id != 'R02';

  void deleteRobot(String id) {
    if (!canDelete(id)) return;
    robots.removeWhere((r) => r.id == id);
    history.removeWhere((c) => c.robotId == id);
    if (selectedRobotId == id) {
      selectedRobotId = robots.first.id;
      isStopped = false;
      safeMode = selectedRobot.safeMode;
      speed = limitSpeed(selectedRobot.speed, safeMode);
    }
  }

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

  bool move(String direction) {
    if (!canMove) return false;
    final command = _record(direction, speed);
    selectedRobot.battery = (selectedRobot.battery - 1).clamp(0, 100);
    _mqtt.publishCommand(selectedRobot, command);
    return true;
  }

  void stop() {
    if (!canMove) return;
    isStopped = true;
    final command = _record('STOP', 0);
    _mqtt.publishCommand(selectedRobot, command);
  }

  void resume() => isStopped = false;

  void toggleConnection() =>
      selectedRobot.isConnected = !selectedRobot.isConnected;

  void setConnection(String id, bool value) =>
      robotById(id).isConnected = value;

  void saveSettings({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    selectedRobot
      ..name = name.trim()
      ..speed = limitSpeed(startSpeed, safe)
      ..safeMode = safe
      ..broker = broker.trim().isEmpty ? Robot.defaultBroker : broker.trim()
      ..port = port
      ..topic = topic.trim().isEmpty
          ? 'robopilot/${selectedRobot.id}/cmd'
          : topic.trim();
    safeMode = safe;
    speed = selectedRobot.speed;
  }

  void resetSettings() {
    final initial = defaultRobot(selectedRobotId);
    saveSettings(
      name: selectedRobotId == 'R01' || selectedRobotId == 'R02'
          ? initial.name
          : selectedRobot.name,
      startSpeed: initial.speed,
      safe: initial.safeMode,
      broker: Robot.defaultBroker,
      port: Robot.defaultPort,
      topic: 'robopilot/$selectedRobotId/cmd',
    );
  }

  void clearHistory() => history.clear();

  static String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Le nom est obligatoire';
    if (name.length < 3) return 'Au moins 3 caractères';
    return null;
  }

  static String? validatePort(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 1 || parsed > 65535) {
      return 'Port invalide (1–65535)';
    }
    return null;
  }

  static String? validateNotEmpty(String? value, String label) {
    if ((value?.trim() ?? '').isEmpty) return '$label obligatoire';
    return null;
  }

  RobotCommand _record(String direction, int commandSpeed) {
    final command = RobotCommand(
      robotId: selectedRobotId,
      direction: direction,
      speed: commandSpeed,
      timestamp: _clock(),
    );
    history.insert(0, command);
    if (history.length > maxHistory) history.removeLast();
    return command;
  }
}
