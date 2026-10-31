enum BookingStatus {
  pending,
  confirmed,
  completed,
  cancelled;

  static BookingStatus fromValue(String value) {
    return switch (value) {
      'confirmed' => BookingStatus.confirmed,
      'completed' => BookingStatus.completed,
      'cancelled' => BookingStatus.cancelled,
      _ => BookingStatus.pending,
    };
  }

  String get label => switch (this) {
    BookingStatus.pending => 'Pendente',
    BookingStatus.confirmed => 'Confirmado',
    BookingStatus.completed => 'Concluído',
    BookingStatus.cancelled => 'Cancelado',
  };
}

class TimeSlot {
  const TimeSlot({
    required this.startsAt,
    required this.endsAt,
    this.professionalId,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final String? professionalId;
}

class Booking {
  const Booking({
    required this.id,
    required this.clientId,
    required this.establishmentId,
    required this.serviceId,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    required this.totalCents,
    required this.depositCents,
    this.professionalId,
  });

  final String id;
  final String clientId;
  final String establishmentId;
  final String serviceId;
  final String? professionalId;
  final DateTime startsAt;
  final DateTime endsAt;
  final BookingStatus status;
  final int totalCents;
  final int depositCents;
}
