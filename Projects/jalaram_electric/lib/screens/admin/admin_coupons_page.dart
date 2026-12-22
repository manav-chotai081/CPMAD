import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminCouponsPage extends StatelessWidget {
  const AdminCouponsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  void _showAddCouponDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final codeCtrl = TextEditingController();
    final valCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '500');
    final maxCtrl = TextEditingController(text: '500');
    bool saving = false;

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) => AlertDialog(
          title: const Text(
            'Add Coupon',
            style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Code (e.g. DIWALI15) *',
                    ),
                    validator: (v) {
                      final code = (v ?? '').trim().toUpperCase();
                      if (code.isEmpty) return 'Coupon code is required';
                      if (availableCoupons.value.any((c) => c.code == code)) {
                        return 'Coupon $code already exists';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: valCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Discount % (1–100) *'),
                    validator: (v) {
                      final val = int.tryParse((v ?? '').trim());
                      if (val == null || val < 1 || val > 100) {
                        return 'Enter a percentage between 1 and 100';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min Order (₹) *'),
                    validator: (v) {
                      final val = int.tryParse((v ?? '').trim());
                      if (val == null || val < 0) {
                        return 'Enter 0 or a positive amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Max Discount (₹) *'),
                    validator: (v) {
                      final val = int.tryParse((v ?? '').trim());
                      if (val == null || val < 0) {
                        return 'Enter 0 or a positive cap';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dlgCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () {
                      if (!formKey.currentState!.validate()) return;
                      setDlgState(() => saving = true);
                      final err = adminAddCoupon(
                        CouponModel(
                          code: codeCtrl.text.trim().toUpperCase(),
                          type: 'percent',
                          value: int.parse(valCtrl.text.trim()),
                          minOrder: int.parse(minCtrl.text.trim()),
                          maxDiscount: int.parse(maxCtrl.text.trim()),
                        ),
                      );
                      if (!context.mounted) return;
                      if (err != null) {
                        setDlgState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(dlgCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coupon saved successfully'),
                          backgroundColor: navyBlue,
                        ),
                      );
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Coupons',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
                itemBuilder: (context, index) {
                  final c = coupons[index];
                  return ListTile(
                    leading: const Icon(Icons.percent, color: navyBlue),
                    title: Text(
                      c.code,
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${c.type == 'percent' ? '${c.value}% OFF' : '₹${c.value} OFF'} • Min order ₹${c.minOrder}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'toggle') {
                          final updated = CouponModel(
                            code: c.code,
                            type: c.type,
                            value: c.value,
                            minOrder: c.minOrder,
                            maxDiscount: c.maxDiscount,
                            active: !c.active,
                          );
                          adminAddCoupon(updated);
                        } else if (value == 'delete') {
                          await FirebaseFirestore.instance
                              .collection('coupons')
                              .doc(c.code)
                              .delete();
                          availableCoupons.value = List<CouponModel>.from(
                            coupons,
                          )..removeAt(index);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(c.active ? 'Deactivate' : 'Activate'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                      child: Text(
                        c.active ? 'Active' : 'Inactive',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
