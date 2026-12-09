class Event {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime eventDate;
  final String category;
  final bool isRsvp;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.category,
    this.isRsvp = false,
  });

  Event copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? eventDate,
    String? category,
    bool? isRsvp,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      eventDate: eventDate ?? this.eventDate,
      category: category ?? this.category,
      isRsvp: isRsvp ?? this.isRsvp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'eventDate': eventDate.toIso8601String(),
      'category': category,
      'isRsvp': isRsvp,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Event(
      id: docId ?? (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      eventDate: map['eventDate'] != null
          ? DateTime.tryParse(map['eventDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      category: (map['category'] ?? 'General').toString(),
      isRsvp: map['isRsvp'] == true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Event &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.location == location &&
        other.eventDate == eventDate &&
        other.category == category &&
        other.isRsvp == isRsvp;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      location,
      eventDate,
      category,
      isRsvp,
    );
  }
}

