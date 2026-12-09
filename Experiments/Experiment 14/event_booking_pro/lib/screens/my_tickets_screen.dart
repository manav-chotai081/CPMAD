import 'package:flutter/material.dart';
import '../state/event_booking_state.dart';

class MyTicketsScreen extends StatelessWidget {
  final EventBookingState state;

  const MyTicketsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final bookings = state.bookings;

        return Scaffold(
          body: bookings.isEmpty
              ? const Center(
                  key: Key('no_tickets_placeholder'),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.confirmation_number_outlined, size: 70, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No ticket reservations yet.',
                        style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text('Browse events and book your passes!'),
                    ],
                  ),
                )
              : ListView.builder(
                  key: const Key('tickets_list_view'),
                  padding: const EdgeInsets.all(12),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final item = bookings[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.bookingId,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'CONFIRMED',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Text(
                              item.eventTitle,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text('Attendee: ${item.userName} (${item.userEmail})'),
                            Text('Seats Booked: ${item.ticketsCount} Pass(es)'),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total: ₹${item.totalAmount.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                                ),
                                TextButton.icon(
                                  key: Key('cancel_${item.bookingId}'),
                                  onPressed: () {
                                    state.cancelBooking(item.bookingId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Booking cancelled.')),
                                    );
                                  },
                                  icon: const Icon(Icons.cancel, color: Colors.red, size: 16),
                                  label: const Text('Cancel', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

