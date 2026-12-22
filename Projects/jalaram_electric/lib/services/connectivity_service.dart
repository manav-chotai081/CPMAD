import 'package:flutter/foundation.dart';
import 'connectivity_stub.dart'
    if (dart.library.js_interop) 'connectivity_web.dart'
    if (dart.library.io) 'connectivity_io.dart';

final ValueNotifier<bool> isAppOffline = ValueNotifier<bool>(false);

bool _monitorStarted = false;

void startConnectivityMonitor() {
  if (_monitorStarted) return;
  _monitorStarted = true;
  listenPlatformConnectivity((isOnline) {
    isAppOffline.value = !isOnline;
  });
}

Future<bool> checkConnectivityNow() async {
  final online = await checkPlatformOnline();
  isAppOffline.value = !online;
  return online;
}

