import 'package:flutter/material.dart';
import '../models/event_models.dart';
import '../state/event_booking_state.dart';

class BookingFormScreen extends StatefulWidget {
  final EventItem event;
  final EventBookingState state;

  const BookingFormScreen({super.key, required this.event, required this.state});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  int _ticketQuantity = 1;
  bool _agreedToTerms = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.state.currentUserEmail ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  double get _totalPrice => widget.event.ticketPrice * _ticketQuantity;

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      setState(() => _error = 'Please accept booking terms and conditions.');
      return;
    }

    setState(() => _error = null);

    try {
      final success = await widget.state.createBooking(
        eventId: widget.event.id,
        userName: _nameController.text.trim(),
        userEmail: _emailController.text.trim(),
        ticketsCount: _ticketQuantity,
      );

      if (success && mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Booking Confirmed!'),
              ],
            ),
            content: Text(
              'Successfully reserved $_ticketQuantity ticket(s) for "${widget.event.title}". Total: ₹${_totalPrice.toStringAsFixed(0)}.',
            ),
            actions: [
              ElevatedButton(
                key: const Key('booking_success_ok_button'),
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Back to details
                  Navigator.pop(context); // Back to catalog
                },
                child: const Text('View Bookings'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Reservation'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Price per seat: ₹${widget.event.ticketPrice.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.indigo),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),

              // Inputs
              TextFormField(
                key: const Key('attendee_name_field'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Enter your full name' : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                key: const Key('attendee_email_field'),
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address for E-Ticket',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.contains('@') ? null : 'Enter valid email',
              ),
              const SizedBox(height: 16),

              // Ticket Quantity Stepper
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Number of Tickets:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          IconButton(
                            key: const Key('decrease_ticket_btn'),
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                            onPressed: _ticketQuantity > 1
                                ? () => setState(() => _ticketQuantity--)
                                : null,
                          ),
                          Text(
                            '$_ticketQuantity',
                            key: const Key('ticket_quantity_text'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            key: const Key('increase_ticket_btn'),
                            icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                            onPressed: _ticketQuantity < widget.event.availableSeats
                                ? () => setState(() => _ticketQuantity++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Terms & Conditions Checkbox
              CheckboxListTile(
                key: const Key('terms_checkbox'),
                value: _agreedToTerms,
                onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                title: const Text('I agree to the Event Guidelines & Refund Policy.'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              // Grand Total Display
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount:', style: TextStyle(fontSize: 16)),
                  Text(
                    '₹${_totalPrice.toStringAsFixed(0)}',
                    key: const Key('booking_total_price'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                key: const Key('confirm_booking_submit_btn'),
                onPressed: _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Complete Booking & Pay', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

