import 'dart:async';
import 'dart:math';

class ShakeEvent {
  final double acceleration;
  final DateTime timestamp;

  ShakeEvent({required this.acceleration, required this.timestamp});
}

abstract class ShakeSensorService {
  Stream<ShakeEvent> get shakeStream;
  void simulateShake();
}

class MockShakeSensorService implements ShakeSensorService {
  final StreamController<ShakeEvent> _controller = StreamController<ShakeEvent>.broadcast();

  @override
  Stream<ShakeEvent> get shakeStream => _controller.stream;

  @override
  void simulateShake() {
    _controller.add(ShakeEvent(acceleration: 15.5, timestamp: DateTime.now()));
  }
}

