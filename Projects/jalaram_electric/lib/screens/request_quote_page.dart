import 'package:flutter/material.dart';

class RequestQuotePage extends StatefulWidget {
  const RequestQuotePage({super.key});

  @override
  State<RequestQuotePage> createState() => _RequestQuotePageState();
}

class _RequestQuotePageState extends State<RequestQuotePage> {
  static const Color navyBlue = Color(0xFF001F54);
  final _formKey = GlobalKey<FormState>();
  final _productsCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _productsCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Request a Quote')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                'Bulk Purchase Quotation',
                style: TextStyle(
                  color: navyBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _productsCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Product List (e.g., 1.5mm Wire, 32A MCB)',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter product list' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _qtyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Estimated Quantities',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter quantities' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Additional Notes (Optional)',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    _productsCtrl.clear();
                    _qtyCtrl.clear();
                    _notesCtrl.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Quote request sent! We will contact you shortly.',
                        ),
                        backgroundColor: navyBlue,
                      ),
                    );
                  },
                  child: const Text('Submit Quote Request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
