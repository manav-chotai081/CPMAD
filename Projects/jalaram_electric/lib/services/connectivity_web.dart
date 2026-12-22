import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<bool> checkPlatformOnline() async {
  return web.window.navigator.onLine;
}

void listenPlatformConnectivity(void Function(bool isOnline) onChange) {
  onChange(web.window.navigator.onLine);
  web.window.addEventListener(
    'online',
    ((web.Event _) => onChange(true)).toJS,
  );
  web.window.addEventListener(
    'offline',
    ((web.Event _) => onChange(false)).toJS,
  );
}

