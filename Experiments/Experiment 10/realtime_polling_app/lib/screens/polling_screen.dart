import 'package:flutter/material.dart';
import '../models/poll_option.dart';
import '../services/polling_service.dart';

class PollingScreen extends StatefulWidget {
  final PollingService? pollingService;

  const PollingScreen({super.key, this.pollingService});

  @override
  State<PollingScreen> createState() => _PollingScreenState();
}

class _PollingScreenState extends State<PollingScreen> {
  late PollingService _service;
  String? _votedOptionId;

  @override
  void initState() {
    super.initState();
    _service = widget.pollingService ?? MockFirestorePollingService();
  }

  void _vote(String optionId) {
    _service.castVote(optionId);
    setState(() {
      _votedOptionId = optionId;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your vote was recorded in real-time!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Time Live Polling'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            key: const Key('reset_votes_button'),
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Votes',
            onPressed: () {
              _service.resetVotes();
              setState(() {
                _votedOptionId = null;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Question of the Day:',
              style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Which technology do you prefer for building modern mobile apps?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Real-time Poll Results with StreamBuilder
            Expanded(
              child: StreamBuilder<List<PollOption>>(
                stream: _service.getPollStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final options = snapshot.data ?? [];
                  int totalVotes = 0;
                  for (final opt in options) {
                    totalVotes += opt.votes;
                  }

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Real-Time Votes:', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              '$totalVotes votes',
                              key: const Key('total_votes_text'),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          key: const Key('poll_options_list'),
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final option = options[index];
                            final double percentage =
                                totalVotes > 0 ? (option.votes / totalVotes) : 0.0;

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          option.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        ElevatedButton(
                                          key: Key('vote_button_${option.id}'),
                                          onPressed: () => _vote(option.id),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _votedOptionId == option.id
                                                ? Colors.green
                                                : Colors.deepOrange,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          ),
                                          child: Text(_votedOptionId == option.id ? 'Voted' : 'Vote'),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: percentage,
                                        minHeight: 10,
                                        backgroundColor: Colors.grey.shade200,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          _votedOptionId == option.id ? Colors.green : Colors.deepOrange,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${option.votes} votes',
                                          style: const TextStyle(color: Colors.black54),
                                        ),
                                        Text(
                                          '${(percentage * 100).toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.deepOrange,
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
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

