import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color navyBlue = Color(0xFF001F54);
  final _formKey = GlobalKey<FormState>();
  int _activeStep = 0; // 0: Address, 1: Shipping, 2: Payment, 3: Review
  String _deliveryType = 'Home Delivery';
  bool _useSavedAddress = true;
  bool _submitting = false;

  final _couponController = TextEditingController(text: appliedCoupon.value);
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _line2Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  String? get _savedAddressText {
    if (addresses.value.isNotEmpty) {
      return addresses.value.first.formatted;
    }
    final profileAddr = currentUser.value?.address ?? '';
    return profileAddr.isNotEmpty ? profileAddr : null;
  }

  String _resolvedAddress(String? savedAddr, bool showNewForm) {
    if (_deliveryType == 'Store Pickup') return 'Store Pickup - Jalaram Electric';
    if (!showNewForm && savedAddr != null) return savedAddr;
    final street = '${_line1Ctrl.text.trim()}, ${_line2Ctrl.text.trim()}'.trim();
    return '$street, ${_cityCtrl.text.trim()}, ${_stateCtrl.text.trim()} - ${_pinCtrl.text.trim()}';
  }

  Future<void> _goToPayment(String? savedAddr, bool showNewForm) async {
    if (_submitting) return;
    if (cartItems.value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Your cart is empty.'), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    String finalAddress = 'Store Pickup - Jalaram Electric';
    if (_deliveryType == 'Home Delivery') {
      if (!showNewForm && savedAddr != null) {
        finalAddress = savedAddr;
      } else {
        if (!(_formKey.currentState?.validate() ?? false)) {
          setState(() => _activeStep = 0);
          return;
        }
        final fullName = '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();
        final street = '${_line1Ctrl.text.trim()}, ${_line2Ctrl.text.trim()}'.trim();
        final newAddr = DeliveryAddress(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: fullName,
          phone: _phoneCtrl.text.trim(),
          street: street,
          city: _cityCtrl.text.trim(),
          state: _stateCtrl.text.trim(),
          pinCode: _pinCtrl.text.trim(),
          isDefault: addresses.value.isEmpty,
        );
        setState(() => _submitting = true);
        await saveAddress(newAddr);
        if (!mounted) return;
        setState(() => _submitting = false);
        finalAddress = newAddr.formatted;
      }
    }

    Navigator.pushNamed(
      context,
      '/payment',
      arguments: {
        'deliveryType': _deliveryType,
        'address': finalAddress,
      },
    );
  }

  Widget _buildStepCard({
    required int stepIndex,
    required String title,
    required Widget content,
  }) {
    final isOpen = _activeStep == stepIndex;
    final isDone = _activeStep > stepIndex;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: isOpen || isDone ? navyBlue : Colors.white,
              foregroundColor: isOpen || isDone ? Colors.white : navyBlue,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: navyBlue),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${stepIndex + 1}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isOpen || isDone ? Colors.white : navyBlue,
                  ),
                ),
              ),
            ),
            if (stepIndex < 3)
              Container(
                width: 1.5,
                height: isOpen ? 24 : 18,
                color: navyBlue.withValues(alpha: 0.25),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isOpen ? navyBlue : navyBlue.withValues(alpha: 0.16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => setState(() => _activeStep = stepIndex),
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isOpen) ...[
                  const SizedBox(height: 14),
                  content,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = cartItems.value;
    final subtotal = calculateCartSubtotal();
    final totals = calculateCheckoutTotals(
      subtotal: subtotal,
      couponCode: appliedCoupon.value,
      deliveryType: _deliveryType,
    );
    final savedAddr = _savedAddressText;
    final showNewForm = savedAddr == null || !_useSavedAddress;

    return Scaffold(
      backgroundColor: navyBlue.withValues(alpha: 0.03),
      appBar: AppBar(
        title: const Text('Checkout'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/cart'),
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18),
            label: const Text('View cart', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Checkout',
                        style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Order subtotal (${items.length} items): ₹${totals.subtotal}',
                        style: const TextStyle(color: navyBlue, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 850;

                      final stepsColumn = Column(
                        children: [
                          _buildStepCard(
                            stepIndex: 0,
                            title: 'Shipping address',
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (savedAddr != null) ...[
                                  CheckboxListTile(
                                    value: _useSavedAddress,
                                    activeColor: navyBlue,
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Use saved address',
                                        style: TextStyle(color: navyBlue, fontWeight: FontWeight.w600)),
                                    subtitle: Text(savedAddr),
                                    onChanged: (v) => setState(() => _useSavedAddress = v ?? true),
                                  ),
                                  CheckboxListTile(
                                    value: !_useSavedAddress,
                                    activeColor: navyBlue,
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Add another address',
                                        style: TextStyle(color: navyBlue, fontWeight: FontWeight.w600)),
                                    onChanged: (v) => setState(() => _useSavedAddress = !(v ?? false)),
                                  ),
                                ],
                                if (showNewForm) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _firstNameCtrl,
                                          decoration: const InputDecoration(labelText: 'FIRST NAME *'),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _lastNameCtrl,
                                          decoration: const InputDecoration(labelText: 'LAST NAME *'),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(labelText: 'PHONE NUMBER *'),
                                    validator: (v) =>
                                        (v == null || !isValidMobile(v)) ? 'Valid 10-digit phone' : null,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _line1Ctrl,
                                          decoration: const InputDecoration(
                                              labelText: 'ADDRESS 1 - STREET *'),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _line2Ctrl,
                                          decoration: const InputDecoration(
                                              labelText: 'ADDRESS 2 - AREA / LANDMARK'),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _pinCtrl,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(labelText: 'PIN CODE *'),
                                          validator: (v) =>
                                              (v == null || !isValidPinCode(v)) ? '6-digit PIN' : null,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _cityCtrl,
                                          decoration: const InputDecoration(labelText: 'CITY *'),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _stateCtrl,
                                          decoration: const InputDecoration(labelText: 'STATE *'),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (!showNewForm || (_formKey.currentState?.validate() ?? false)) {
                                        setState(() => _activeStep = 1);
                                      }
                                    },
                                    child: const Text('Continue to shipping method'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildStepCard(
                            stepIndex: 1,
                            title: 'Shipping method',
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment(value: 'Home Delivery', label: Text('Home Delivery')),
                                    ButtonSegment(value: 'Store Pickup', label: Text('Store Pickup (FREE)')),
                                  ],
                                  selected: {_deliveryType},
                                  onSelectionChanged: (s) => setState(() => _deliveryType = s.first),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () => setState(() => _activeStep = 2),
                                  child: const Text('Continue to payment'),
                                ),
                              ],
                            ),
                          ),
                          _buildStepCard(
                            stepIndex: 2,
                            title: 'Payment',
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Cash on Delivery, UPI QR, Credit/Debit Card, and Net Banking are available on the next step.',
                                  style: TextStyle(color: navyBlue),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => setState(() => _activeStep = 3),
                                  child: const Text('Continue to review'),
                                ),
                              ],
                            ),
                          ),
                          _buildStepCard(
                            stepIndex: 3,
                            title: 'Review & place order',
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Delivering via $_deliveryType to:\n${_resolvedAddress(savedAddr, showNewForm)}',
                                  style: const TextStyle(color: navyBlue),
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  height: 46,
                                  child: ElevatedButton(
                                    onPressed: _submitting
                                        ? null
                                        : () => _goToPayment(savedAddr, showNewForm),
                                    child: Text(_submitting ? 'Processing...' : 'Proceed to Payment'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );

                      final summaryColumn = Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: navyBlue.withValues(alpha: 0.14)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Summary',
                              style: TextStyle(color: navyBlue, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 42,
                                    child: TextField(
                                      controller: _couponController,
                                      decoration: const InputDecoration(
                                        hintText: 'Enter code',
                                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                SizedBox(
                                  height: 42,
                                  width: 44,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                                    onPressed: () {
                                      final res = validateCoupon(subtotal, _couponController.text);
                                      setState(() {
                                        appliedCoupon.value = res.valid
                                            ? _couponController.text.trim().toUpperCase()
                                            : '';
                                      });
                                      if (res.message.isNotEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(res.message),
                                            backgroundColor: res.valid ? navyBlue : Colors.red.shade700,
                                          ),
                                        );
                                      }
                                    },
                                    child: const Icon(Icons.arrow_forward, size: 18),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _SummaryRow('Subtotal', '₹${totals.subtotal}'),
                            if (totals.discount > 0) _SummaryRow('Discount', '-₹${totals.discount}'),
                            _SummaryRow(
                              'Shipping',
                              totals.deliveryFee == 0 ? 'FREE' : '₹${totals.deliveryFee}',
                            ),
                            const _SummaryRow('Estimated tax', 'Included'),
                            const Divider(height: 22),
                            _SummaryRow('Total', '₹${totals.total}', bold: true),
                            const Divider(height: 24),
                            Text(
                              'Cart (${items.length} Items)',
                              style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            ...items.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        c.product.imageUrl,
                                        width: 42,
                                        height: 42,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.electrical_services,
                                          color: navyBlue,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.product.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: navyBlue,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Qty: ${c.quantity}',
                                            style: TextStyle(
                                              color: navyBlue.withValues(alpha: 0.7),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '₹${c.effectiveUnitPrice * c.quantity}',
                                      style: const TextStyle(
                                        color: navyBlue,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 20),
                            const Text('Need help?',
                                style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                onPressed: () => Navigator.pushNamed(context, '/help'),
                                child: const Text('Visit our Help Center',
                                    style: TextStyle(color: navyBlue, decoration: TextDecoration.underline)),
                              ),
                            ),
                            Text(
                              'Call us: +91 98765 43210\nMon-Sat 9am-8pm IST',
                              style: TextStyle(color: navyBlue.withValues(alpha: 0.75), fontSize: 12),
                            ),
                          ],
                        ),
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 7, child: stepsColumn),
                            const SizedBox(width: 24),
                            Expanded(flex: 3, child: summaryColumn),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          stepsColumn,
                          const SizedBox(height: 20),
                          summaryColumn,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    final style = TextStyle(
      color: navyBlue,
      fontSize: bold ? 16 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
