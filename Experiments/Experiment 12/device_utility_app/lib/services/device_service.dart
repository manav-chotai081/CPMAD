import 'dart:async';
import '../models/device_models.dart';

abstract class DeviceService {
  Future<String?> pickImageFromCamera({bool grantPermission = true});
  Future<String?> pickImageFromGallery({bool grantPermission = true});
  Stream<AccelerometerReading> getAccelerometerStream();
  Future<GpsLocation> getCurrentLocation({bool grantPermission = true});
}

class MockDeviceService implements DeviceService {
  final StreamController<AccelerometerReading> _sensorController =
      StreamController<AccelerometerReading>.broadcast();

  AccelerometerReading _currentReading = AccelerometerReading(x: 0.12, y: 9.81, z: 0.05);

  MockDeviceService() {
    _sensorController.add(_currentReading);
  }

  void emitReading(double x, double y, double z) {
    _currentReading = AccelerometerReading(x: x, y: y, z: z);
    _sensorController.add(_currentReading);
  }

  @override
  Future<String?> pickImageFromCamera({bool grantPermission = true}) async {
    if (!grantPermission) {
      throw Exception('Camera permission denied by user.');
    }
    return 'captured_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  @override
  Future<String?> pickImageFromGallery({bool grantPermission = true}) async {
    if (!grantPermission) {
      throw Exception('Gallery access permission denied.');
    }
    return 'selected_gallery_image.png';
  }

  @override
  Stream<AccelerometerReading> getAccelerometerStream() async* {
    yield _currentReading;
    yield* _sensorController.stream;
  }

  @override
  Future<GpsLocation> getCurrentLocation({bool grantPermission = true}) async {
    if (!grantPermission) {
      throw Exception('Location permission denied.');
    }
    return GpsLocation(
      latitude: 23.0225,
      longitude: 72.5714,
      address: 'Ahmedabad, Gujarat, India',
      timestamp: DateTime.now(),
    );
  }
}

