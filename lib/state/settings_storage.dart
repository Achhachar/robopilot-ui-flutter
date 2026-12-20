import 'package:shared_preferences/shared_preferences.dart';

import '../models/robot.dart';
import 'robot_controller.dart';

/// Sauvegarde locale des paramètres (nom, vitesse de départ, mode prudent).
class SettingsStorage {
  static Future<void> load(RobotController controller) async {
    final prefs = await SharedPreferences.getInstance();
    for (final robot in controller.robots) {
      robot.name = prefs.getString('${robot.id}.name') ?? robot.name;
      robot.speed = prefs.getInt('${robot.id}.speed') ?? robot.speed;
      robot.safeMode = prefs.getBool('${robot.id}.safe') ?? robot.safeMode;
    }
    final selected = controller.selectedRobot;
    controller.safeMode = selected.safeMode;
    controller.speed =
        RobotController.limitSpeed(selected.speed, selected.safeMode);
  }

  static Future<void> save(Robot robot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${robot.id}.name', robot.name);
    await prefs.setInt('${robot.id}.speed', robot.speed);
    await prefs.setBool('${robot.id}.safe', robot.safeMode);
  }
}
