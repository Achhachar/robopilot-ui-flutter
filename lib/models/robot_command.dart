class RobotCommand {
  final String robotId;
  final String direction;
  final int speed;
  final DateTime timestamp;

  const RobotCommand({
    required this.robotId,
    required this.direction,
    required this.speed,
    required this.timestamp,
  });

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
