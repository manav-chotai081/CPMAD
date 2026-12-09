import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';

class QuoteScreen extends StatefulWidget {
  final QuoteService? quoteService;

  const QuoteScreen({super.key, this.quoteService});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  late QuoteService _service;
  late Future<Quote> _quoteFuture;
  String _selectedCategory = 'all';

  final List<String> _categories = [
    'all',
    'motivational',
    'technology',
    'wisdom',
    'life',
  ];

  @override
  void initState() {
    super.initState();
    _service = widget.quoteService ?? QuoteService();
    _loadQuote();
  }

  void _loadQuote() {
    setState(() {
      _quoteFuture = _service.fetchRandomQuote(category: _selectedCategory);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspiring Quotes'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Category selector (Post-Experiment Task enhancement)
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.category, color: Colors.teal),
                    const SizedBox(width: 12),
                    const Text(
                      'Category:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButton<String>(
                        key: const Key('category_dropdown'),
                        value: _selectedCategory,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: _categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null && newValue != _selectedCategory) {
                            setState(() {
                              _selectedCategory = newValue;
                            });
                            _loadQuote();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // FutureBuilder to display Quote with Loading, Error, and Success states
            Expanded(
              child: Center(
                child: FutureBuilder<Quote>(
                  future: _quoteFuture,
                  builder: (context, snapshot) {
                    // Loading State
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            key: Key('loading_indicator'),
                            color: Colors.teal,
                          ),
                          SizedBox(height: 16),
                          Text('Fetching inspiring quote...'),
                        ],
                      );
                    }

                    // Error State
                    if (snapshot.hasError) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 60, color: Colors.red),
                          const SizedBox(height: 12),
                          const Text(
                            'Failed to load quote',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            key: const Key('retry_button'),
                            onPressed: _loadQuote,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      );
                    }

                    // Empty State Check
                    if (!snapshot.hasData || snapshot.data!.content.isEmpty) {
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 60, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('No quote available at this moment.'),
                        ],
                      );
                    }

                    // Success State
                    final quote = snapshot.data!;
                    return Card(
                      key: const Key('quote_card'),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.format_quote,
                              size: 48,
                              color: Colors.teal,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '"${quote.content}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '- ${quote.author}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Button to fetch another quote
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                key: const Key('new_quote_button'),
                onPressed: _loadQuote,
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'Fetch New Quote',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

