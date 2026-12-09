import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:device_utility_app/models/device_models.dart';
import 'package:device_utility_app/services/device_service.dart';
import 'package:device_utility_app/screens/device_utility_screen.dart';

class FailingPermissionDeviceService extends MockDeviceService {
  @override
  Future<String?> pickImageFromCamera({bool grantPermission = true}) {
    return super.pickImageFromCamera(grantPermission: false);
  }
}

void main() {
  test('Device models instantiate properly', () {
    final reading = AccelerometerReading(x: 1.0, y: 2.0, z: 3.0);
    expect(reading.x, 1.0);
    expect(reading.y, 2.0);
    expect(reading.z, 3.0);

    final loc = GpsLocation(
      latitude: 23.0,
      longitude: 72.0,
      address: 'Test City',
      timestamp: DateTime.now(),
    );
    expect(loc.latitude, 23.0);
    expect(loc.address, 'Test City');
  });

  testWidgets('DeviceUtilityScreen handles camera image selection, sensor stream, and location fetching',
      (WidgetTester tester) async {
    final service = MockDeviceService();

    await tester.pumpWidget(
      MaterialApp(
        home: DeviceUtilityScreen(deviceService: service),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Check sensor readings initial display
    expect(find.text('Live Accelerometer Data'), findsOneWidget);
    expect(find.text('0.12'), findsOneWidget);
    expect(find.text('9.81'), findsOneWidget);

    // 2. Pick image from Camera
    await tester.tap(find.byKey(const Key('camera_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('image_preview_box')), findsOneWidget);
    expect(find.textContaining('captured_photo_'), findsOneWidget);

    // 3. Fetch GPS Location
    await tester.tap(find.byKey(const Key('get_location_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('location_details_box')), findsOneWidget);
    expect(find.text('Latitude: 23.0225'), findsOneWidget);
    expect(find.text('Address: Ahmedabad, Gujarat, India'), findsOneWidget);
  });

  testWidgets('DeviceUtilityScreen displays error banner on permission denial',
      (WidgetTester tester) async {
    final failingService = FailingPermissionDeviceService();

    await tester.pumpWidget(
      MaterialApp(
        home: DeviceUtilityScreen(deviceService: failingService),
      ),
    );

    await tester.pumpAndSettle();

    // Tap camera which throws permission denial
    await tester.tap(find.byKey(const Key('camera_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('permission_error_banner')), findsOneWidget);
    expect(find.text('Camera permission denied by user.'), findsOneWidget);
  });
}
