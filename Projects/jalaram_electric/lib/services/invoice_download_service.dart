import 'dart:convert';
import '../config/store_config.dart';
import 'shop_state.dart';
import 'invoice_download_stub.dart'
    if (dart.library.js_interop) 'invoice_download_web.dart';

String amountInWords(int number) {
  if (number == 0) return 'Zero Rupees Only';
  const ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];
  const tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'SevenTy',
    'Eighty',
    'Ninety',
  ];

  String twoDigits(int n) {
    if (n < 20) return ones[n];
    final t = tens[n ~/ 10].replaceAll('SevenTy', 'Seventy');
    final o = ones[n % 10];
    return o.isEmpty ? t : '$t $o';
  }

  String threeDigits(int n) {
    if (n < 100) return twoDigits(n);
    final h = '${ones[n ~/ 100]} Hundred';
    final rem = n % 100;
    return rem == 0 ? h : '$h ${twoDigits(rem)}';
  }

  final parts = <String>[];
  var rem = number;
  if (rem >= 10000000) {
    parts.add('${twoDigits(rem ~/ 10000000)} Crore');
    rem %= 10000000;
  }
  if (rem >= 100000) {
    parts.add('${twoDigits(rem ~/ 100000)} Lakh');
    rem %= 100000;
  }
  if (rem >= 1000) {
    parts.add('${twoDigits(rem ~/ 1000)} Thousand');
    rem %= 1000;
  }
  if (rem > 0) {
    parts.add(threeDigits(rem));
  }
  return '${parts.join(' ').trim()} Rupees Only';
}

String buildInvoiceHtml(OrderModel order) {
  final gstIncluded = ((order.subtotal - order.discount) * 18 / 118).round();
  final rows = List.generate(order.items.length, (i) {
    final c = order.items[i];
    final total = c.effectiveUnitPrice * c.quantity;
    return '<tr><td>${i + 1}</td><td>${c.product.title}</td><td>Rs. ${c.effectiveUnitPrice}</td><td>${c.quantity}</td><td>Rs. $total</td></tr>';
  }).join();

  return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>Tax Invoice INV-${order.orderNumber}</title>
  <style>
    body { font-family: Arial, sans-serif; color: #0B1F45; padding: 32px; max-width: 780px; margin: auto; }
    .header { display: flex; justify-content: space-between; border-bottom: 2px solid #0B1F45; padding-bottom: 14px; }
    .brand { font-size: 22px; font-weight: bold; color: #0B1F45; }
    .meta { text-align: right; font-size: 13px; }
    .addresses { display: flex; justify-content: space-between; margin-top: 18px; gap: 20px; font-size: 13px; }
    .addr-box { flex: 1; }
    table { width: 100%; border-collapse: collapse; margin-top: 20px; font-size: 13px; }
    th, td { border-bottom: 1px solid #e2e6ed; padding: 10px; text-align: left; }
    th { background: #eef3fa; color: #0B1F45; }
    .totals { text-align: right; margin-top: 16px; font-size: 14px; }
    .grand { font-size: 18px; font-weight: bold; color: #0B1F45; }
    .words { margin-top: 14px; font-size: 13px; }
    .footer { display: flex; justify-content: space-between; margin-top: 32px; font-size: 12px; border-top: 1px solid #e2e6ed; padding-top: 14px; }
  </style>
</head>
<body>
  <div class="header">
    <div>
      <div class="brand">${StoreConfig.brandUpper}</div>
      <div>${StoreConfig.address}</div>
      <div>Email: ${StoreConfig.email} | Tel: ${StoreConfig.phone}</div>
      <div><strong>GSTIN:</strong> ${configuredGstin.value}</div>
    </div>
    <div class="meta">
      <div style="font-weight:bold;font-size:15px;">TAX INVOICE / RETAIL BILL</div>
      <div>Invoice No: INV-${order.orderNumber}</div>
      <div>Date: ${order.createdAt}</div>
      <div>Payment Mode: ${order.paymentMethod} (${order.paymentStatus})</div>
    </div>
  </div>
  <div class="addresses">
    <div class="addr-box">
      <strong>BILLED TO (BUYER)</strong><br />
      ${order.address}
    </div>
    <div class="addr-box">
      <strong>SHIPPED TO (DELIVERY)</strong><br />
      ${order.deliveryType}<br />
      ${order.address}
    </div>
  </div>
  <table>
    <thead><tr><th>S.No.</th><th>Item Description</th><th>Unit Price</th><th>Qty</th><th>Total (INR)</th></tr></thead>
    <tbody>$rows</tbody>
  </table>
  <div class="totals">
    <div>Subtotal: Rs. ${order.subtotal}</div>
    ${order.discount > 0 ? '<div>Discount: -Rs. ${order.discount}</div>' : ''}
    <div>GST (18% Included): Rs. $gstIncluded</div>
    <div>Shipping Fee: ${order.deliveryFee == 0 ? 'FREE' : 'Rs. ${order.deliveryFee}'}</div>
    <div class="grand">Grand Total: Rs. ${order.total}</div>
  </div>
  <div class="words"><strong>Amount in Words:</strong> ${amountInWords(order.total)}</div>
  <div class="footer">
    <div>
      <strong>Terms &amp; Conditions:</strong><br />
      1. All electrical items carry manufacturer warranty as applicable.<br />
      2. Contact ${StoreConfig.email} for returns or exchanges.<br />
      3. This is a computer generated invoice and does not require a physical signature.
    </div>
    <div style="text-align:right;">
      <strong>For Jalaram Electric</strong><br /><br /><br />
      _______________________<br />
      Authorized Signatory
    </div>
  </div>
</body>
</html>
''';
}

String _pdfEscape(String text) {
  final ascii = text
      .replaceAll('₹', 'Rs.')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('•', '*')
      .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
  return ascii
      .replaceAll('\\', '\\\\')
      .replaceAll('(', '\\(')
      .replaceAll(')', '\\)');
}

List<String> _wrapText(String text, int maxChars) {
  final clean = text.replaceAll('\n', ' ').trim();
  if (clean.isEmpty) return [''];
  final words = clean.split(RegExp(r'\s+'));
  final lines = <String>[];
  var current = '';
  for (final word in words) {
    if (current.isEmpty) {
      current = word;
    } else if (current.length + 1 + word.length <= maxChars) {
      current = '$current $word';
    } else {
      lines.add(current);
      current = word;
    }
  }
  if (current.isNotEmpty) lines.add(current);
  return lines;
}

List<int> buildInvoicePdfBytes(OrderModel order) {
  final gstIncluded = ((order.subtotal - order.discount) * 18 / 118).round();
  final buf = StringBuffer();

  void drawText(
    double x,
    double y,
    String text, {
    bool bold = false,
    double size = 10,
    String rgb = '0.043 0.122 0.271',
  }) {
    final font = bold ? '/F2' : '/F1';
    buf.writeln('BT');
    buf.writeln('$rgb rg');
    buf.writeln('$font ${size.toStringAsFixed(1)} Tf');
    buf.writeln('1 0 0 1 ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} Tm');
    buf.writeln('(${_pdfEscape(text)}) Tj');
    buf.writeln('ET');
  }

  void drawRightText(
    double rightX,
    double y,
    String text, {
    bool bold = false,
    double size = 10,
    String rgb = '0.043 0.122 0.271',
  }) {
    // Approximate Helvetica width (~0.52 * size per char) for clean right alignment.
    final estWidth = text.length * size * 0.50;
    drawText(rightX - estWidth, y, text, bold: bold, size: size, rgb: rgb);
  }

  void fillRect(double x, double y, double w, double h, String rgb) {
    buf.writeln('$rgb rg');
    buf.writeln(
      '${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ${w.toStringAsFixed(1)} ${h.toStringAsFixed(1)} re f',
    );
  }

  void strokeRect(
    double x,
    double y,
    double w,
    double h,
    String rgb, {
    double lineWidth = 0.8,
  }) {
    buf.writeln('${lineWidth.toStringAsFixed(2)} w');
    buf.writeln('$rgb RG');
    buf.writeln(
      '${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ${w.toStringAsFixed(1)} ${h.toStringAsFixed(1)} re S',
    );
  }

  void drawLine(
    double x1,
    double y1,
    double x2,
    double y2,
    String rgb, {
    double lineWidth = 0.8,
  }) {
    buf.writeln('${lineWidth.toStringAsFixed(2)} w');
    buf.writeln('$rgb RG');
    buf.writeln(
      '${x1.toStringAsFixed(1)} ${y1.toStringAsFixed(1)} m ${x2.toStringAsFixed(1)} ${y2.toStringAsFixed(1)} l S',
    );
  }

  const navy = '0.043 0.122 0.271';
  const muted = '0.280 0.340 0.430';
  const border = '0.886 0.902 0.929';
  const headerTint = '0.933 0.953 0.980';
  const green = '0.086 0.639 0.290';

  // Outer receipt card on A4 (595 x 842)
  const cardLeft = 32.0;
  const cardRight = 563.0;
  const cardWidth = cardRight - cardLeft;
  const innerLeft = 48.0;
  const innerRight = 547.0;

  fillRect(cardLeft, 36, cardWidth, 770, '1 1 1');
  strokeRect(cardLeft, 36, cardWidth, 770, border, lineWidth: 1.0);

  // Header left: Brand & contact
  drawText(innerLeft, 774, StoreConfig.brandUpper, bold: true, size: 16, rgb: navy);
  drawText(innerLeft, 756, StoreConfig.address, size: 9.5, rgb: muted);
  drawText(
    innerLeft,
    742,
    'Email: ${StoreConfig.email} | Tel: ${StoreConfig.phone}',
    size: 9.5,
    rgb: muted,
  );
  drawText(
    innerLeft,
    728,
    'GSTIN: ${configuredGstin.value}',
    bold: true,
    size: 9.5,
    rgb: navy,
  );

  // Header right: Invoice Metadata
  drawRightText(
    innerRight,
    774,
    'TAX INVOICE / RETAIL BILL',
    bold: true,
    size: 12.5,
    rgb: navy,
  );
  drawRightText(
    innerRight,
    756,
    'Invoice No: INV-${order.orderNumber}',
    bold: true,
    size: 9.5,
    rgb: navy,
  );
  drawRightText(innerRight, 742, 'Date: ${order.createdAt}', size: 9.5, rgb: muted);
  drawRightText(
    innerRight,
    728,
    'Payment Mode: ${order.paymentMethod} (${order.paymentStatus})',
    size: 9.5,
    rgb: muted,
  );

  drawLine(innerLeft, 712, innerRight, 712, navy, lineWidth: 1.2);

  // Addresses row
  var y = 694.0;
  drawText(innerLeft, y, 'BILLED TO (BUYER)', bold: true, size: 9.5, rgb: navy);
  drawText(308, y, 'SHIPPED TO (DELIVERY)', bold: true, size: 9.5, rgb: navy);
  y -= 14;
  drawText(innerLeft, y, 'Customer', size: 9.5, rgb: muted);
  drawText(308, y, order.deliveryType, size: 9.5, rgb: muted);

  final addrLines = _wrapText(order.address, 38);
  for (final line in addrLines.take(3)) {
    y -= 13;
    drawText(innerLeft, y, line, size: 9.5, rgb: muted);
    drawText(308, y, line, size: 9.5, rgb: muted);
  }

  // Table header
  y -= 24;
  fillRect(innerLeft, y - 6, innerRight - innerLeft, 22, headerTint);
  drawText(innerLeft + 8, y + 1, 'S.No.', bold: true, size: 9.5, rgb: navy);
  drawText(innerLeft + 44, y + 1, 'Item Description', bold: true, size: 9.5, rgb: navy);
  drawRightText(396, y + 1, 'Unit Price', bold: true, size: 9.5, rgb: navy);
  drawRightText(458, y + 1, 'Qty', bold: true, size: 9.5, rgb: navy);
  drawRightText(innerRight - 8, y + 1, 'Total', bold: true, size: 9.5, rgb: navy);
  y -= 16;

  // Table rows
  for (var i = 0; i < order.items.length; i++) {
    if (y < 230) break;
    final c = order.items[i];
    final lineTotal = c.effectiveUnitPrice * c.quantity;
    final titleLines = _wrapText(c.product.title, 40);
    final rowTop = y;
    drawText(innerLeft + 8, rowTop, '${i + 1}', size: 9.5, rgb: navy);
    for (var l = 0; l < titleLines.length && l < 2; l++) {
      drawText(
        innerLeft + 44,
        rowTop - (l * 12),
        titleLines[l],
        size: 9.5,
        rgb: navy,
      );
    }
    drawRightText(396, rowTop, 'Rs. ${c.effectiveUnitPrice}', size: 9.5, rgb: navy);
    drawRightText(458, rowTop, '${c.quantity}', size: 9.5, rgb: navy);
    drawRightText(
      innerRight - 8,
      rowTop,
      'Rs. $lineTotal',
      bold: true,
      size: 9.5,
      rgb: navy,
    );
    final rowHeight = titleLines.length > 1 ? 28.0 : 20.0;
    y -= rowHeight;
    drawLine(innerLeft, y + 6, innerRight, y + 6, border, lineWidth: 0.6);
  }

  // Totals block
  y -= 10;
  drawRightText(innerRight - 8, y, 'Subtotal: Rs. ${order.subtotal}', size: 10, rgb: navy);
  if (order.discount > 0) {
    y -= 15;
    drawRightText(
      innerRight - 8,
      y,
      'Discount: -Rs. ${order.discount}',
      size: 10,
      rgb: green,
    );
  }
  y -= 15;
  drawRightText(
    innerRight - 8,
    y,
    'GST (18% Included): Rs. $gstIncluded',
    size: 10,
    rgb: muted,
  );
  y -= 15;
  drawRightText(
    innerRight - 8,
    y,
    'Shipping Fee: ${order.deliveryFee == 0 ? 'FREE' : 'Rs. ${order.deliveryFee}'}',
    size: 10,
    rgb: muted,
  );
  y -= 20;
  drawRightText(
    innerRight - 8,
    y,
    'Grand Total: Rs. ${order.total}',
    bold: true,
    size: 13,
    rgb: navy,
  );

  // Amount in words
  y -= 24;
  drawText(
    innerLeft,
    y,
    'Amount in Words: ${amountInWords(order.total)}',
    bold: true,
    size: 9.5,
    rgb: navy,
  );

  // Footer
  const footerLineY = 124.0;
  drawLine(innerLeft, footerLineY, innerRight, footerLineY, border, lineWidth: 0.8);
  drawText(innerLeft, 108, 'Terms & Conditions:', bold: true, size: 9.5, rgb: navy);
  drawText(
    innerLeft,
    95,
    '1. All electrical items carry manufacturer warranty as applicable.',
    size: 8.5,
    rgb: muted,
  );
  drawText(
    innerLeft,
    83,
    '2. Contact ${StoreConfig.email} for returns or exchanges.',
    size: 8.5,
    rgb: muted,
  );
  drawText(
    innerLeft,
    71,
    '3. This is a computer generated invoice and does not require a physical signature.',
    size: 8.5,
    rgb: muted,
  );

  drawRightText(innerRight, 108, 'For Jalaram Electric', bold: true, size: 9.5, rgb: navy);
  drawLine(430, 74, innerRight, 74, muted, lineWidth: 0.7);
  drawRightText(innerRight, 61, 'Authorized Signatory', size: 8.5, rgb: muted);

  final streamStr = buf.toString();

  final objects = <String>[
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
    '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n',
    '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> >> endobj\n',
    '4 0 obj << /Length ${streamStr.length} >>\nstream\n$streamStr\nendstream\nendobj\n',
    '5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n',
    '6 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >> endobj\n',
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
