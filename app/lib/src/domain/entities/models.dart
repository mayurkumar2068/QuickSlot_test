class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
  });

  final int id;
  final String name;
  final String username;
  final String email;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  final String accessToken;
  final String tokenType;
  final AppUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.location,
    required this.sport,
    required this.pricePerHour,
  });

  final int id;
  final String name;
  final String location;
  final String sport;
  final double pricePerHour;

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'] as int,
      name: json['name'] as String,
      location: json['location'] as String,
      sport: json['sport'] as String,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
    );
  }
}

class SlotStatus {
  const SlotStatus({
    required this.slotId,
    required this.startHour,
    required this.endHour,
    required this.label,
    required this.status,
    required this.bookingId,
    required this.bookedByUserId,
  });

  final int slotId;
  final int startHour;
  final int endHour;
  final String label;
  final String status;
  final int? bookingId;
  final int? bookedByUserId;

  bool get isAvailable => status == 'available';

  factory SlotStatus.fromJson(Map<String, dynamic> json) {
    return SlotStatus(
      slotId: json['slot_id'] as int,
      startHour: json['start_hour'] as int,
      endHour: json['end_hour'] as int,
      label: json['label'] as String,
      status: json['status'] as String,
      bookingId: json['booking_id'] as int?,
      bookedByUserId: json['booked_by_user_id'] as int?,
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.venueId,
    required this.venueName,
    required this.slotId,
    required this.slotLabel,
    required this.bookingDate,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final int venueId;
  final String venueName;
  final int slotId;
  final String slotLabel;
  final DateTime bookingDate;
  final DateTime createdAt;

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      venueId: json['venue_id'] as int,
      venueName: json['venue_name'] as String,
      slotId: json['slot_id'] as int,
      slotLabel: json['slot_label'] as String,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'venue_id': venueId,
      'venue_name': venueName,
      'slot_id': slotId,
      'slot_label': slotLabel,
      'booking_date': bookingDate.toIso8601String().split('T').first,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
