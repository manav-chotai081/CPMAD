class EventItem {
  final String id;
  final String title;
  final String category; // 'Tech', 'Music', 'Sports', 'Cultural'
  final String location;
  final String date;
  final double ticketPrice;
  final String description;
  final int totalSeats;
  int availableSeats;

  EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.ticketPrice,
    required this.description,
    required this.totalSeats,
    required this.availableSeats,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'location': location,
      'date': date,
      'ticketPrice': ticketPrice,
      'description': description,
      'totalSeats': totalSeats,
      'availableSeats': availableSeats,
    };
  }

  factory EventItem.fromMap(Map<String, dynamic> map) {
    return EventItem(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      category: (map['category'] ?? 'General').toString(),
      location: (map['location'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      ticketPrice: map['ticketPrice'] is num ? (map['ticketPrice'] as num).toDouble() : 0.0,
      description: (map['description'] ?? '').toString(),
      totalSeats: map['totalSeats'] is int ? map['totalSeats'] : 100,
      availableSeats: map['availableSeats'] is int ? map['availableSeats'] : 100,
    );
  }
}

class BookingRecord {
  final String bookingId;
  final String eventId;
  final String eventTitle;
  final String userName;
  final String userEmail;
  final int ticketsCount;
  final double totalAmount;
  final DateTime bookedAt;

  BookingRecord({
    required this.bookingId,
    required this.eventId,
    required this.eventTitle,
    required this.userName,
    required this.userEmail,
    required this.ticketsCount,
    required this.totalAmount,
    required this.bookedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'userName': userName,
      'userEmail': userEmail,
      'ticketsCount': ticketsCount,
      'totalAmount': totalAmount,
      'bookedAt': bookedAt.toIso8601String(),
    };
  }

  factory BookingRecord.fromMap(Map<String, dynamic> map) {
    return BookingRecord(
      bookingId: (map['bookingId'] ?? '').toString(),
      eventId: (map['eventId'] ?? '').toString(),
      eventTitle: (map['eventTitle'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      userEmail: (map['userEmail'] ?? '').toString(),
      ticketsCount: map['ticketsCount'] is int ? map['ticketsCount'] : 1,
      totalAmount: map['totalAmount'] is num ? (map['totalAmount'] as num).toDouble() : 0.0,
      bookedAt: map['bookedAt'] != null
          ? DateTime.tryParse(map['bookedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

