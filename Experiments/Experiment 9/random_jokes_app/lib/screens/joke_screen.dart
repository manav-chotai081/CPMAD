import 'package:flutter/material.dart';
import '../models/joke.dart';
import '../services/joke_service.dart';

class JokeScreen extends StatefulWidget {
  final JokeService? jokeService;

  const JokeScreen({super.key, this.jokeService});

  @override
  State<JokeScreen> createState() => _JokeScreenState();
}

class _JokeScreenState extends State<JokeScreen> {
  late JokeService _service;
  late Future<Joke> _jokeFuture;
  bool _showPunchline = false;

  @override
  void initState() {
    super.initState();
    _service = widget.jokeService ?? JokeService();
    _loadJoke();
  }

  void _loadJoke() {
    setState(() {
      _showPunchline = false;
      _jokeFuture = _service.fetchRandomJoke();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Random Jokes App'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FutureBuilder<Joke>(
                  future: _jokeFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            key: Key('loading_indicator'),
                            color: Colors.deepPurple,
                          ),
                          SizedBox(height: 16),
                          Text('Fetching a funny joke...'),
                        ],
                      );
                    }

                    if (snapshot.hasError) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 60, color: Colors.red),
                          const SizedBox(height: 12),
                          const Text(
                            'Failed to load joke',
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
                            onPressed: _loadJoke,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: Text('No joke found.'));
                    }

                    final joke = snapshot.data!;
                    return Card(
                      key: const Key('joke_card'),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(
                                joke.type.toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: Colors.deepPurple,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              joke.setup,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (!_showPunchline)
                              ElevatedButton(
                                key: const Key('reveal_punchline_button'),
                                onPressed: () {
                                  setState(() {
                                    _showPunchline = true;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber,
                                  foregroundColor: Colors.black87,
                                ),
                                child: const Text('Show Punchline!'),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  joke.punchline,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepPurple.shade800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                key: const Key('next_joke_button'),
                onPressed: _loadJoke,
                icon: const Icon(Icons.sentiment_very_satisfied),
                label: const Text(
                  'Next Joke',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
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

