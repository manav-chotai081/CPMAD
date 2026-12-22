import 'dart:async';
import 'dart:io';

Timer? _pollTimer;

Future<bool> checkPlatformOnline() async {
  try {
    final result = await InternetAddress.lookup('firestore.googleapis.com')
        .timeout(const Duration(seconds: 4));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

void listenPlatformConnectivity(void Function(bool isOnline) onChange) {
  _pollTimer?.cancel();
  checkPlatformOnline().then(onChange);
  _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
    onChange(await checkPlatformOnline());
  });
}

