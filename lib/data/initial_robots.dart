import '../models/robot.dart';

const List<Robot> defaultRobots = [
  Robot(
    id: 'R01',
    name: 'LIMO Mini',
    battery: 85,
    isConnected: true,
    speed: 30,
    safeMode: true,
  ),
  Robot(
    id: 'R02',
    name: 'Rover Test',
    battery: 55,
    isConnected: false,
    speed: 20,
    safeMode: false,
  ),
];

List<Robot> createInitialRobots() {
  return defaultRobots.map((robot) => robot.copyWith()).toList();
}

Robot getDefaultRobotById(String id) {
  return defaultRobots.firstWhere(
    (robot) => robot.id == id,
    orElse: () => defaultRobots.first,
  ).copyWith();
}
