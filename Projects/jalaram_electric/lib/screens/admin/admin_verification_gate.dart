import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/auth_state.dart';

class AdminVerificationCard extends StatefulWidget {
  final VoidCallback onVerified;
  final VoidCallback onCancel;

  const AdminVerificationCard({
    super.key,
    required this.onVerified,
    required this.onCancel,
  });

  @override
  State<AdminVerificationCard> createState() => _AdminVerificationCardState();
}

class _AdminVerificationCardState extends State<AdminVerificationCard> {
  static const Color navyBlue = Color(0xFF0B1F45);
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  bool _obscure = true;
  String? _errorText;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (verifyAdminSecondFactor(_codeCtrl.text)) {
      widget.onVerified();
    } else {
      setState(() {
        _errorText = 'Invalid 15-digit admin verification code.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: navyBlue.withValues(alpha: 0.15)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 48,
                  color: navyBlue,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Admin 2nd-Step Verification',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 15-digit admin security code to continue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: navyBlue.withValues(alpha: 0.72),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '15-Digit Security Code',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _codeCtrl,
                  obscureText: _obscure,
                  keyboardType: TextInputType.number,
                  maxLength: 15,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter 15-digit code',
                    prefixIcon: const Icon(Icons.pin_outlined),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show code' : 'Hide code',
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    errorText: _errorText,
                  ),
                  validator: (val) {
                    final trimmed = (val ?? '').trim();
                    if (trimmed.length != 15) {
                      return 'Please enter all 15 digits.';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyBlue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submit,
                    child: const Text('Verify & Continue'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: widget.onCancel,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> showAdminVerificationDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: AdminVerificationCard(
        onVerified: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    ),
  );
  return result == true;
}

