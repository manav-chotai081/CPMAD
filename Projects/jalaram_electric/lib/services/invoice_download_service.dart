import 'dart:convert';
import 'shop_state.dart';
import 'invoice_download_stub.dart'
    if (dart.library.js_interop) 'invoice_download_web.dart';

String buildInvoiceHtml(OrderModel order) {
  final rows = order.items
      .map(
        (c) =>
            '<tr><td>${c.product.title}</td><td>${c.quantity}</td><td>₹${c.effectiveUnitPrice * c.quantity}</td></tr>',
      )
      .join();

  return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>Invoice INV-${order.orderNumber}</title>
  <style>
    body { font-family: Arial, sans-serif; color: #001F54; padding: 32px; max-width: 720px; margin: auto; }
    h1 { margin-bottom: 4px; }
    table { width: 100%; border-collapse: collapse; margin-top: 20px; }
    th, td { border: 1px solid #d0d7e2; padding: 10px; text-align: left; }
    th { background: #f2f5fa; }
    .total { font-size: 18px; font-weight: bold; margin-top: 16px; }
  </style>
</head>
<body>
  <h1>JALARAM ELECTRIC</h1>
  <p>GSTIN: 24ABCDE1234F1Z5</p>
  <hr />
  <p><strong>Invoice No:</strong> INV-${order.orderNumber}<br />
  <strong>Date:</strong> ${order.createdAt}<br />
  <strong>Payment:</strong> ${order.paymentMethod} (${order.paymentStatus})<br />
  <strong>Billing Address:</strong> ${order.address}</p>
  <table>
    <thead><tr><th>Item</th><th>Qty</th><th>Amount</th></tr></thead>
    <tbody>$rows</tbody>
  </table>
  <p>Subtotal (incl. GST): ₹${order.subtotal}</p>
  <p>Discount: -₹${order.discount}</p>
  <p>Delivery Fee: ${order.deliveryFee == 0 ? 'FREE' : '₹${order.deliveryFee}'}</p>
  <p class="total">Total Paid: ₹${order.total}</p>
</body>
</html>
''';
}

String _pdfEscape(String text) {
  return text
      .replaceAll('\\', '\\\\')
      .replaceAll('(', '\\(')
      .replaceAll(')', '\\)')
      .replaceAll('₹', 'Rs.');
}

List<int> buildInvoicePdfBytes(OrderModel order) {
  final lines = <String>[
    'JALARAM ELECTRIC - GST INVOICE',
    'GSTIN: 24ABCDE1234F1Z5',
    '------------------------------------------------------------',
    'Invoice No: INV-${order.orderNumber}',
    'Date: ${order.createdAt}',
    'Payment: ${order.paymentMethod} (${order.paymentStatus})',
    'Address: ${order.address}',
    '------------------------------------------------------------',
    'Items:',
    ...order.items.map(
      (c) =>
          '- ${c.product.title} x${c.quantity}  Rs.${c.effectiveUnitPrice * c.quantity}',
    ),
    '------------------------------------------------------------',
    'Subtotal (incl. GST): Rs.${order.subtotal}',
    'Discount: -Rs.${order.discount}',
    'Delivery Fee: ${order.deliveryFee == 0 ? 'FREE' : 'Rs.${order.deliveryFee}'}',
    'TOTAL PAID: Rs.${order.total}',
  ];

  final streamBuf = StringBuffer();
  streamBuf.writeln('BT');
  streamBuf.writeln('/F1 11 Tf');
  var y = 760;
  for (final line in lines) {
    if (y < 40) break;
    streamBuf.writeln('1 0 0 1 40 $y Tm (${_pdfEscape(line)}) Tj');
    y -= 18;
  }
  streamBuf.writeln('ET');
  final streamStr = streamBuf.toString();

  final objects = <String>[
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
    '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n',
    '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n',
    '4 0 obj << /Length ${streamStr.length} >>\nstream\n$streamStr\nendstream\nendobj\n',
    '5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n',
  ];

  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(pdf.length);
    pdf.write(obj);
  }
  final xrefPos = pdf.length;
  pdf.writeln('xref');
  pdf.writeln('0 ${objects.length + 1}');
  pdf.writeln('0000000000 65535 f ');
  for (var i = 1; i < offsets.length; i++) {
    pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer << /Size ${objects.length + 1} /Root 1 0 R >>');
  pdf.writeln('startxref');
  pdf.writeln('$xrefPos');
  pdf.writeln('%%EOF');
  return utf8.encode(pdf.toString());
}

Future<String> downloadInvoiceReceipt(OrderModel order) async {
  final fileName = 'Invoice-${order.orderNumber}.pdf';
  final bytes = buildInvoicePdfBytes(order);
  return saveFileBytes(fileName, bytes, mimeType: 'application/pdf');
}

Future<String> downloadCsvFile(String fileName, String csvContent) async {
  return saveFileBytes(
    fileName,
    utf8.encode(csvContent),
    mimeType: 'text/csv;charset=utf-8',
  );
}

