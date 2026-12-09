class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String tag;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.tag = 'General',
  });

  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    String? tag,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      tag: tag ?? this.tag,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'tag': tag,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Note(
      id: docId ?? (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      content: (map['content'] ?? '').toString(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      tag: (map['tag'] ?? 'General').toString(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Note &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.createdAt == createdAt &&
        other.tag == tag;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, content, createdAt, tag);
  }
}

