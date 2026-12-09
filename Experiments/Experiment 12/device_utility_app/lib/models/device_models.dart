class AccelerometerReading {
  final double x;
  final double y;
  final double z;

  AccelerometerReading({required this.x, required this.y, required this.z});
}

class GpsLocation {
  final double latitude;
  final double longitude;
  final String address;
  final DateTime timestamp;

  GpsLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
  });
}

