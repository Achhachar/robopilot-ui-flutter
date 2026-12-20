/// Un robot fictif. Aucun matériel réel n'est piloté.
class Robot {
  Robot({
    required this.id,
    required this.name,
    required this.battery,
    required this.isConnected,
    required this.speed,
    required this.safeMode,
  });

  final String id;
  String name;
  int battery;
  bool isConnected;
  int speed; // vitesse de départ (%)
  bool safeMode;
}
