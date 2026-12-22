import 'package:flutter/material.dart';
import '../config/store_config.dart';
import '../services/auth_state.dart';
import '../services/invoice_download_service.dart';
import '../services/shop_state.dart';

class InvoicePage extends StatelessWidget {
  final OrderModel order;
  const InvoicePage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color headerTint = Color(0xFFEEF3FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  @override
  Widget build(BuildContext context) {
    final gstIncluded = ((order.subtotal - order.discount) * 18 / 118).round();
    final customerName = currentUser.value?.name.isNotEmpty == true
        ? currentUser.value!.name
        : 'Customer';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        title: const Text('Tax Invoice / Retail Bill'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderGrey),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Logo + Company Details | Tax Invoice Metadata
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 520;
                          final leftCol = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/app_logo.png',
                                    height: 36,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.bolt,
                                      color: navyBlue,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Flexible(
                                    child: Text(
                                      StoreConfig.brandUpper,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: navyBlue,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                '${StoreConfig.address}\nEmail: ${StoreConfig.email} | Tel: ${StoreConfig.phone}',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'GSTIN: ${configuredGstin.value}',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          );

                          final rightCol = Column(
                            crossAxisAlignment: wide
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TAX INVOICE / RETAIL BILL',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Invoice No: INV-${order.orderNumber}',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Date: ${order.createdAt}',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                'Payment Mode: ${order.paymentMethod} (${order.paymentStatus})',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );

                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: leftCol),
                                const SizedBox(width: 16),
                                rightCol,
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              leftCol,
                              const SizedBox(height: 14),
                              rightCol,
                            ],
                          );
                        },
                      ),
                      const Divider(height: 28, color: navyBlue),
                      // Billed To / Shipped To
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 460;
                          final billed = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'BILLED TO (BUYER)',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$customerName\n${order.address}',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          );
                          final shipped = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SHIPPED TO (DELIVERY)',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.deliveryType}\n${order.address}',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          );
                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: billed),
                                const SizedBox(width: 20),
                                Expanded(child: shipped),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              billed,
                              const SizedBox(height: 12),
                              shipped,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      // Itemized Table
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: headerTint,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                'S.No.',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Text(
                                'Item Description',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Unit Price',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 34,
                              child: Text(
                                'Qty',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Total',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...List.generate(order.items.length, (i) {
                        final c = order.items[i];
                        final rowTotal = c.effectiveUnitPrice * c.quantity;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: borderGrey),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Text(
                                  c.product.title,
                                  style: const TextStyle(
                                    color: navyBlue,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Rs. ${c.effectiveUnitPrice}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              SizedBox(
                                width: 34,
                                child: Text(
                                  '${c.quantity}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Rs. $rowTotal',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: navyBlue,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Subtotal: Rs. ${order.subtotal}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (order.discount > 0)
                              Text(
                                'Discount: -Rs. ${order.discount}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            Text(
                              'GST (18% Included): Rs. $gstIncluded',
                              style: const TextStyle(fontSize: 13),
                            ),
                            Text(
                              'Shipping Fee: ${order.deliveryFee == 0 ? 'FREE' : 'Rs. ${order.deliveryFee}'}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Grand Total: Rs. ${order.total}',
                              style: const TextStyle(
                                color: navyBlue,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Amount in Words: ${amountInWords(order.total)}',
                        style: const TextStyle(
                          color: navyBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Divider(height: 28, color: borderGrey),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Terms & Conditions:',
                                  style: TextStyle(
                                    color: navyBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '1. All electrical items carry manufacturer warranty as applicable.\n'
                                  '2. Contact ${StoreConfig.email} for returns or exchanges.\n'
                                  '3. This is a computer generated invoice and does not require a physical signature.',
                                  style: TextStyle(
                                    color: navyBlue.withValues(alpha: 0.7),
                                    fontSize: 11,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'For Jalaram Electric',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Container(
                                width: 130,
                                height: 1,
                                color: navyBlue.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Authorized Signatory',
                                style: TextStyle(
                                  color: navyBlue.withValues(alpha: 0.7),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyBlue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final saved = await downloadInvoiceReceipt(order);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('PDF Receipt downloaded: $saved'),
                          backgroundColor: navyBlue,
                        ),
                      );
                    },
                    icon: const Icon(Icons.download),
                    label: const Text('Download PDF Receipt'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
