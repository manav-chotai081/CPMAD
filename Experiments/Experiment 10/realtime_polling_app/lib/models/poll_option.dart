class PollOption {
  final String id;
  final String title;
  final int votes;

  PollOption({
    required this.id,
    required this.title,
    required this.votes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'votes': votes,
    };
  }

  factory PollOption.fromMap(Map<String, dynamic> map, String docId) {
    return PollOption(
      id: docId,
      title: (map['title'] ?? '').toString(),
      votes: map['votes'] is int ? map['votes'] : int.tryParse(map['votes'].toString()) ?? 0,
    );
  }
}

