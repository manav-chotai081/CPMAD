import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/payment_service.dart';
import '../services/shop_state.dart';
import 'order_confirmation_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _line2Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _couponCtrl = TextEditingController(text: appliedCoupon.value);

  String _selectedState = 'Gujarat';
  String _selectedCountry = 'India';
  bool _sameBillingAddress = true;
  bool _useSavedAddress = true;
  String _deliveryType = 'Home Delivery';
  String _selectedMethod = 'Cash on Delivery';
  bool _submitting = false;

  late final String _idempotencyKey =
      DateTime.now().microsecondsSinceEpoch.toString();

  static const List<String> _indianStates = [
    'Gujarat',
    'Maharashtra',
    'Rajasthan',
    'Delhi',
    'Karnataka',
    'Tamil Nadu',
    'Uttar Pradesh',
    'Madhya Pradesh',
    'West Bengal',
    'Other',
  ];

  static const List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'Cash on Delivery',
      'label': 'Cash on Delivery',
      'icon': Icons.local_shipping_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    final user = currentUser.value;
    if (user != null) {
      _emailCtrl.text = user.email;
      _firstNameCtrl.text = user.firstName;
      _lastNameCtrl.text = user.lastName;
      _phoneCtrl.text = user.mobile;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    _couponCtrl.dispose();
    super.dispose();
  }

  void _applyCoupon(int subtotal) {
    final res = validateCoupon(subtotal, _couponCtrl.text);
    setState(() {
      appliedCoupon.value =
          res.valid ? _couponCtrl.text.trim().toUpperCase() : '';
    });
    if (res.message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: res.valid ? Colors.green.shade700 : Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _completeOrder(String? savedAddr, bool showNewForm) async {
    if (_submitting) return;
    if (cartItems.value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Your cart is empty.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    String finalAddress = 'Store Pickup - Jalaram Electric';
    if (_deliveryType == 'Home Delivery') {
      if (!showNewForm && savedAddr != null) {
        finalAddress = savedAddr;
      } else {
        if (!(_formKey.currentState?.validate() ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please complete all required address fields.'),
              backgroundColor: Colors.red.shade700,
            ),
          );
          return;
        }
        final fullName =
            '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();
        final line2 = _line2Ctrl.text.trim();
        final street = line2.isEmpty
            ? _line1Ctrl.text.trim()
            : '${_line1Ctrl.text.trim()}, $line2';
        final newAddr = DeliveryAddress(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: fullName,
          phone: _phoneCtrl.text.trim(),
          street: street,
          city: _cityCtrl.text.trim(),
          state: _selectedState,
          pinCode: _pinCtrl.text.trim(),
          isDefault: addresses.value.isEmpty,
        );
        setState(() => _submitting = true);
        await saveAddress(newAddr);
        finalAddress = newAddr.formatted;
      }
    }

    setState(() => _submitting = true);
    try {
      final order = await PaymentService.submitOrder(
        paymentMethod: _selectedMethod,
        deliveryType: _deliveryType,
        address: finalAddress,
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderConfirmationPage(order: order)),
      );
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      final msg = (e.message == null || e.message == 'internal')
          ? 'Order service unavailable (${e.code}). Ensure Cloud Functions are deployed and try again.'
          : e.message!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to place order: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderGrey)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.canPop(context)
                ? Navigator.pop(context)
                : Navigator.pushReplacementNamed(context, '/products'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.chevron_left, color: navyBlue, size: 20),
                if (!isMobile) ...[
                  const SizedBox(width: 2),
                  const Text(
                    'Continue shopping',
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Spacer(),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/app_logo.png',
                  height: 26,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.bolt, color: navyBlue, size: 24),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Secure Checkout',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (!isMobile)
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _HeaderBadge(Icons.verified_outlined, 'Trusted Quality'),
                SizedBox(width: 14),
                _HeaderBadge(Icons.local_shipping_outlined, 'Fast Delivery'),
                SizedBox(width: 14),
                _HeaderBadge(Icons.lock_outline, 'Secure Payment'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildColumn1OrderReview(
    List<CartItem> items,
    CheckoutTotals totals,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '1. REVIEW YOUR ORDER (${items.length} ${items.length == 1 ? 'ITEM' : 'ITEMS'})',
            style: const TextStyle(
              color: navyBlue,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
          const Divider(height: 24, color: borderGrey),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Your cart is empty.',
                style: TextStyle(color: navyBlue),
              ),
            ),
          ...items.map((item) {
            final maxQty = item.product.stockQty.clamp(1, item.product.maxOrderQty);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          item.product.imageUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 56,
                            height: 56,
                            child: Icon(Icons.bolt, color: navyBlue),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            if (item.variantLabel.isNotEmpty)
                              Text(
                                item.variantLabel,
                                style: TextStyle(
                                  color: navyBlue.withValues(alpha: 0.65),
                                  fontSize: 12,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text(
                                  'Qty: ',
                                  style: TextStyle(
                                    color: navyBlue,
                                    fontSize: 12,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: item.quantity.clamp(1, maxQty),
                                  isDense: true,
                                  items: List.generate(
                                    maxQty,
                                    (i) => DropdownMenuItem(
                                      value: i + 1,
                                      child: Text('${i + 1}'),
                                    ),
                                  ),
                                  onChanged: (q) {
                                    if (q != null) {
                                      updateCartQuantity(
                                        item.product.id,
                                        q - item.quantity,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Remove item',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              Icons.close,
                              size: 16,
                              color: navyBlue.withValues(alpha: 0.5),
                            ),
                            onPressed: () => removeFromCart(item.product.id),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            '₹${item.effectiveUnitPrice * item.quantity}',
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: borderGrey),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _couponCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Promo code (JALARAM10)',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: OutlinedButton(
                  onPressed: () => _applyCoupon(totals.subtotal),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
          if (appliedCoupon.value.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Coupon: ${appliedCoupon.value} (-₹${totals.discount})',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      removeCoupon();
                      _couponCtrl.clear();
                    });
                  },
                  child: const Text(
                    'Remove',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 24, color: borderGrey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SUBTOTAL',
                style: TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                '₹${totals.subtotal - totals.discount}',
                style: const TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Select delivery',
            style: TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          _DeliveryOptionTile(
            title: 'Home Delivery',
            subtitle: '2–5 business days, tracking',
            priceText: totals.subtotal >= 999 ? 'FREE' : '₹60',
            selected: _deliveryType == 'Home Delivery',
            onTap: () => setState(() => _deliveryType = 'Home Delivery'),
          ),
          const SizedBox(height: 8),
          _DeliveryOptionTile(
            title: 'Store Pickup',
            subtitle: 'Collect at Jalaram Electric',
            priceText: 'FREE',
            selected: _deliveryType == 'Store Pickup',
            onTap: () => setState(() => _deliveryType = 'Store Pickup'),
          ),
        ],
      ),
    );
  }

  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: navyBlue,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: borderGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: borderGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: navyBlue, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumn2DeliveryAddress(String? savedAddr, bool showNewForm) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGrey),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '2. DELIVERY ADDRESS',
              style: TextStyle(
                color: navyBlue,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _deliveryType == 'Store Pickup'
                  ? 'Store pickup selected — no shipping address needed.'
                  : 'All * fields required',
              style: TextStyle(
                color: navyBlue.withValues(alpha: 0.65),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            if (_deliveryType == 'Home Delivery' && savedAddr != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgGrey,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderGrey),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: CheckboxListTile(
                    value: _useSavedAddress,
                    activeColor: navyBlue,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Use saved address',
                      style: TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      savedAddr,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onChanged: (v) =>
                        setState(() => _useSavedAddress = v ?? true),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_deliveryType == 'Home Delivery' && showNewForm) ...[
              _buildLabeledField(
                label: 'Email address*',
                controller: _emailCtrl,
                hint: 'e.g. name@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || !isValidEmail(v)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              _buildLabeledField(
                label: 'First name*',
                controller: _firstNameCtrl,
                hint: 'First name',
                validator: (v) =>
                    v == null || v.trim().length < 2 ? 'Required' : null,
              ),
              _buildLabeledField(
                label: 'Last name*',
                controller: _lastNameCtrl,
                hint: 'Last name',
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              _buildLabeledField(
                label: 'Telephone*',
                controller: _phoneCtrl,
                hint: '10-digit mobile number',
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || !isValidMobile(v) ? '10-digit mobile required' : null,
              ),
              _buildLabeledField(
                label: 'Delivery address*',
                controller: _line1Ctrl,
                hint: 'House / Flat / Street',
                validator: (v) =>
                    v == null || v.trim().length < 5 ? 'Enter full street address' : null,
              ),
              _buildLabeledField(
                label: 'Apartment / Unit Number',
                controller: _line2Ctrl,
                hint: 'Landmark / Floor (Optional)',
              ),
              _buildLabeledField(
                label: 'City / Suburb*',
                controller: _cityCtrl,
                hint: 'City',
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'State*',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedState,
                      items: _indianStates
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedState = v ?? 'Gujarat'),
                    ),
                  ],
                ),
              ),
              _buildLabeledField(
                label: 'Postcode / PIN Code*',
                controller: _pinCtrl,
                hint: '6-digit PIN',
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || !isValidPinCode(v) ? 'Valid 6-digit PIN required' : null,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Country*',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCountry,
                      items: const [
                        DropdownMenuItem(value: 'India', child: Text('India')),
                      ],
                      onChanged: (v) =>
                          setState(() => _selectedCountry = v ?? 'India'),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  value: _sameBillingAddress,
                  activeColor: navyBlue,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Same billing address',
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => _sameBillingAddress = v ?? true),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildColumn3PaymentAndSummary(
    List<CartItem> items,
    CheckoutTotals totals,
    String? savedAddr,
    bool showNewForm,
  ) {
    final gstIncluded = ((totals.subtotal - totals.discount) * 18 / 118).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Payment Methods Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '3. SELECT PAYMENT METHOD',
                style: TextStyle(
                  color: navyBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 12),
              ..._paymentMethods.map((m) {
                final id = m['id'] as String;
                final selected = _selectedMethod == id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _selectedMethod = id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? bgGrey : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? navyBlue : borderGrey,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            m['icon'] as IconData,
                            color: navyBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              m['label'] as String,
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: selected ? electricBlue : Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgGrey,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderGrey),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: electricBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pay upon delivery. Payment status remains Pending until collected.',
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.75),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Order Summary + Complete Order Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ORDER SUMMARY',
                style: TextStyle(
                  color: navyBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                ),
              ),
              const Divider(height: 22, color: borderGrey),
              ...items.map(
                (it) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${it.quantity} x ${it.product.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: navyBlue, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${it.effectiveUnitPrice * it.quantity}',
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (totals.discount > 0) ...[
                const SizedBox(height: 4),
                _SummaryRow(
                  'Coupon (${appliedCoupon.value})',
                  '-₹${totals.discount}',
                  valueColor: Colors.green.shade700,
                ),
              ],
              const Divider(height: 20, color: borderGrey),
              _SummaryRow('Subtotal', '₹${totals.subtotal}'),
              _SummaryRow(
                'Delivery',
                totals.deliveryFee == 0 ? 'FREE' : '₹${totals.deliveryFee}',
              ),
              _SummaryRow('GST (18% Included)', '₹$gstIncluded'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'ORDER TOTAL',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '₹${totals.total}',
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navyBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _submitting || items.isEmpty
                      ? null
                      : () => _completeOrder(savedAddr, showNewForm),
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'COMPLETE ORDER',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomTrustBar() {
    return Container(
      width: double.infinity,
      color: navyBlue,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: const Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 24,
        runSpacing: 12,
        children: [
          _TrustItem(Icons.verified_outlined, 'Trusted Quality'),
          _TrustItem(Icons.assignment_return_outlined, 'Easy Returns'),
          _TrustItem(Icons.lock_outline, 'Secure Payment'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedAddr = addresses.value.isNotEmpty
        ? addresses.value.first.formatted
        : ((currentUser.value?.address ?? '').isNotEmpty
              ? currentUser.value!.address
              : null);
    final showNewForm = savedAddr == null || !_useSavedAddress;

    return Scaffold(
      backgroundColor: bgGrey,
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: isLoggedIn,
          builder: (context, loggedIn, _) {
            if (!loggedIn) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: borderGrey),
                    ),
                    margin: const EdgeInsets.all(24),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 48,
                            color: navyBlue,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sign in required',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: navyBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please sign in or sign up to proceed to checkout.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: navyBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/signin'),
                              child: const Text('Sign In / Up'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/home',
                                );
                              }
                            },
                            child: const Text('Continue shopping'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return ValueListenableBuilder<List<CartItem>>(
              valueListenable: cartItems,
              builder: (context, items, _) {
            final subtotal = calculateCartSubtotal();
            final totals = calculateCheckoutTotals(
              subtotal: subtotal,
              couponCode: appliedCoupon.value,
              deliveryType: _deliveryType,
            );

            return Column(
              children: [
                LayoutBuilder(
                  builder: (context, c) => _buildHeader(c.maxWidth < 700),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1240),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      if (constraints.maxWidth >= 1060) {
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              flex: 4,
                                              child: _buildColumn1OrderReview(
                                                items,
                                                totals,
                                              ),
                                            ),
                                            const SizedBox(width: 18),
                                            Expanded(
                                              flex: 4,
                                              child:
                                                  _buildColumn2DeliveryAddress(
                                                    savedAddr,
                                                    showNewForm,
                                                  ),
                                            ),
                                            const SizedBox(width: 18),
                                            Expanded(
                                              flex: 4,
                                              child:
                                                  _buildColumn3PaymentAndSummary(
                                                    items,
                                                    totals,
                                                    savedAddr,
                                                    showNewForm,
                                                  ),
                                            ),
                                          ],
                                        );
                                      }
                                      if (constraints.maxWidth >= 700) {
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                children: [
                                                  _buildColumn1OrderReview(
                                                    items,
                                                    totals,
                                                  ),
                                                  const SizedBox(height: 18),
                                                  _buildColumn2DeliveryAddress(
                                                    savedAddr,
                                                    showNewForm,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 18),
                                            Expanded(
                                              child:
                                                  _buildColumn3PaymentAndSummary(
                                                    items,
                                                    totals,
                                                    savedAddr,
                                                    showNewForm,
                                                  ),
                                            ),
                                          ],
                                        );
                                      }
                                      return Column(
                                        children: [
                                          _buildColumn1OrderReview(
                                            items,
                                            totals,
                                          ),
                                          const SizedBox(height: 16),
                                          _buildColumn2DeliveryAddress(
                                            savedAddr,
                                            showNewForm,
                                          ),
                                          const SizedBox(height: 16),
                                          _buildColumn3PaymentAndSummary(
                                            items,
                                            totals,
                                            savedAddr,
                                            showNewForm,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _buildBottomTrustBar(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
          },
        ),
      ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeaderBadge(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF0B1F45)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0B1F45),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustItem(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DeliveryOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String priceText;
  final bool selected;
  final VoidCallback onTap;

  const _DeliveryOptionTile({
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF0B1F45);
    const electricBlue = Color(0xFF1677E8);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F7FA) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? electricBlue : const Color(0xFFE2E6ED),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              priceText,
              style: const TextStyle(
                color: navyBlue,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: navyBlue.withValues(alpha: 0.65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_off,
              color: selected ? electricBlue : Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _SummaryRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF0B1F45);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: navyBlue, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? navyBlue,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
