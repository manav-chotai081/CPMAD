import 'package:flutter/material.dart';
import '../models/event_models.dart';
import '../state/event_booking_state.dart';
import 'event_details_screen.dart';

class EventCatalogScreen extends StatefulWidget {
  final EventBookingState state;

  const EventCatalogScreen({super.key, required this.state});

  @override
  State<EventCatalogScreen> createState() => _EventCatalogScreenState();
}

class _EventCatalogScreenState extends State<EventCatalogScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  double _maxBudget = 1000.0;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['All', 'Tech', 'Music', 'Sports'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final filteredEvents = widget.state.filterEvents(
          query: _searchQuery,
          category: _selectedCategory,
          maxPrice: _maxBudget,
        );

        return Scaffold(
          body: Column(
            children: [
              // Search & Multi-condition filter header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                color: Colors.indigo.shade50,
                child: Column(
                  children: [
                    TextField(
                      key: const Key('search_event_field'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by title or venue...',
                        prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 8),
                    // Category Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              key: Key('chip_$cat'),
                              label: Text(cat),
                              selected: _selectedCategory == cat,
                              selectedColor: Colors.indigo.shade200,
                              onSelected: (_) => setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Event List
              Expanded(
                child: filteredEvents.isEmpty
                    ? const Center(
                        key: Key('no_events_found'),
                        child: Text(
                          'No events found matching your filter criteria.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        key: const Key('events_list_view'),
                        padding: const EdgeInsets.all(12),
                        itemCount: filteredEvents.length,
                        itemBuilder: (context, index) {
                          final event = filteredEvents[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 3,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EventDetailsScreen(
                                      event: event,
                                      state: widget.state,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Chip(
                                          label: Text(
                                            event.category.toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          backgroundColor: Colors.indigo,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        Text(
                                          '₹${event.ticketPrice.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      event.title,
                                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            event.location,
                                            style: const TextStyle(color: Colors.black54, fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 15, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(event.date, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                                        const Spacer(),
                                        Text(
                                          '${event.availableSeats} seats left',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: event.availableSeats < 20 ? Colors.red : Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

