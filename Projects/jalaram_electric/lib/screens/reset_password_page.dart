import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ResetPasswordPage extends StatefulWidget {
  final String? oobCode;
  const ResetPasswordPage({super.key, this.oobCode});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String _password = '';
  bool _obscure = true;
  bool _saving = false;

  static const Color navyBlue = Color(0xFF0B1F45);

  bool get _hasMin => _password.length >= 8;
  bool get _hasUpper => RegExp(r'[A-Z]').hasMatch(_password);
  bool get _hasLower => RegExp(r'[a-z]').hasMatch(_password);
  bool get _hasDigit => RegExp(r'[0-9]').hasMatch(_password);

  @override
  void initState() {
    super.initState();
    if (widget.oobCode != null && widget.oobCode!.isNotEmpty) {
      _codeCtrl.text = widget.oobCode!;
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final code = _codeCtrl.text.trim();
      if (code.isNotEmpty) {
        await FirebaseAuth.instance.verifyPasswordResetCode(code);
        await FirebaseAuth.instance.confirmPasswordReset(
          code: code,
          newPassword: _passwordController.text,
        );
      } else {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          throw FirebaseAuthException(
            code: 'no-current-user',
            message: 'Please sign in or enter your reset link code.',
          );
        }
        await user.updatePassword(_passwordController.text);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated successfully!'),
          backgroundColor: navyBlue,
        ),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'expired-action-code' => 'This reset link has expired. Request a new one.',
        'invalid-action-code' => 'Invalid password reset code.',
        _ => e.message ?? 'Unable to reset password.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (_codeCtrl.text.isEmpty && routeArgs is Map && routeArgs['oobCode'] is String) {
      _codeCtrl.text = routeArgs['oobCode'] as String;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create New Password',
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Reset Code (oobCode from email, if signed out)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    onChanged: (v) => setState(() => _password = v),
                    decoration: InputDecoration(
                      labelText: 'New Password *',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (_) {
                      if (!(_hasMin && _hasUpper && _hasLower && _hasDigit)) {
                        return 'Use 8+ chars with upper, lower & digit';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: _obscure,
                    decoration: const InputDecoration(
                      labelText: 'Confirm Password *',
                    ),
                    validator: (v) => v != _passwordController.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  _Rule('At least 8 characters', _hasMin),
                  _Rule('One uppercase letter', _hasUpper),
                  _Rule('One lowercase letter', _hasLower),
                  _Rule('One number', _hasDigit),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _savePassword,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Password'),
                    ),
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

class _Rule extends StatelessWidget {
  final String text;
  final bool met;
  const _Rule(this.text, this.met);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: met ? Colors.green.shade700 : Colors.grey,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: met ? Colors.green.shade700 : Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
