class Robot {
  final String id;
  final String name;
  final int battery;
  final bool isConnected;
  final int speed;
  final bool safeMode;

  const Robot({
    required this.id,
    required this.name,
    required this.battery,
    required this.isConnected,
    required this.speed,
    required this.safeMode,
  });

  int get effectiveSpeed {
    final clamped = speed.clamp(0, 100);
    if (safeMode && clamped > 40) {
      return 40;
    }
    return clamped;
  }

  Robot copyWith({
    String? id,
    String? name,
    int? battery,
    bool? isConnected,
    int? speed,
    bool? safeMode,
  }) {
    return Robot(
      id: id ?? this.id,
      name: name ?? this.name,
      battery: battery ?? this.battery,
      isConnected: isConnected ?? this.isConnected,
      speed: speed ?? this.speed,
      safeMode: safeMode ?? this.safeMode,
    );
  }
}
