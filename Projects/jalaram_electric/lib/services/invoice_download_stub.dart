import 'dart:io';

Future<String> saveInvoiceHtml(String fileName, String htmlContent) async {
  final file = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName',
  );
  await file.writeAsString(htmlContent);
  return file.path;
}

Future<String> saveFileBytes(
  String fileName,
  List<int> bytes, {
  String mimeType = 'application/octet-stream',
}) async {
  final file = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName',
  );
  await file.writeAsBytes(bytes);
  return file.path;
}
