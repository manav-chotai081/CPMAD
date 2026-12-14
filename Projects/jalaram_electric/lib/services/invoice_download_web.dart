import 'dart:convert';
import 'package:web/web.dart' as web;

Future<String> saveInvoiceHtml(String fileName, String htmlContent) async {
  return saveFileBytes(
    fileName,
    utf8.encode(htmlContent),
    mimeType: 'text/html',
  );
}

Future<String> saveFileBytes(
  String fileName,
  List<int> bytes, {
  String mimeType = 'application/octet-stream',
}) async {
  final encoded = base64Encode(bytes);
  final anchor = web.HTMLAnchorElement()
    ..href = 'data:$mimeType;base64,$encoded'
    ..download = fileName;
  anchor.click();
  return fileName;
}

