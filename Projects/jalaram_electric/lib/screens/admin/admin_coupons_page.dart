import 'package:flutter/material.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminCouponsPage extends StatelessWidget {
  const AdminCouponsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  void _showAddCouponDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    final valCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '500');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Coupon', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code (e.g. DIWALI15)')),
            const SizedBox(height: 8),
            TextField(
              controller: valCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Discount %'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: minCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Min Order (₹)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final code = codeCtrl.text.trim().toUpperCase();
              if (code.isNotEmpty) {
                adminAddCoupon(CouponModel(
                  code: code,
                  type: 'percent',
                  value: int.tryParse(valCtrl.text.trim()) ?? 10,
                  minOrder: int.tryParse(minCtrl.text.trim()) ?? 0,
                ));
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Coupons', style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
                Text('Manage promotional discount codes.'),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddCouponDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Coupon'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ValueListenableBuilder<List<CouponModel>>(
            valueListenable: availableCoupons,
            builder: (context, coupons, _) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
              ),
              child: ListView.separated(
                itemCount: coupons.length,
                separatorBuilder: (_, _) => Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
                itemBuilder: (context, index) {
                  final c = coupons[index];
                  return ListTile(
                    leading: const Icon(Icons.percent, color: navyBlue),
                    title: Text(c.code, style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${c.type == 'percent' ? '${c.value}% OFF' : '₹${c.value} OFF'} • Min order ₹${c.minOrder}'),
                    trailing: Text(c.active ? 'Active' : 'Inactive',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

