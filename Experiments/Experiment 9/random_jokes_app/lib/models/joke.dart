class Joke {
  final int id;
  final String type;
  final String setup;
  final String punchline;

  Joke({
    required this.id,
    required this.type,
    required this.setup,
    required this.punchline,
  });

  factory Joke.fromJson(Map<String, dynamic> json) {
    return Joke(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 1,
      type: (json['type'] ?? 'general').toString(),
      setup: (json['setup'] ?? '').toString(),
      punchline: (json['punchline'] ?? '').toString(),
    );
  }
}

