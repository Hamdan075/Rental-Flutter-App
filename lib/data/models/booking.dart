class Booking {
  final String bookingId;
  final String carId;
  final String customerId;
  final String dealerId;
  final DateTime bookingDate;
  final String status; // e.g., 'pending', 'confirmed', 'completed'

  Booking({
    required this.bookingId,
    required this.carId,
    required this.customerId,
    required this.dealerId,
    required this.bookingDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'carId': carId,
      'customerId': customerId,
      'dealerId': dealerId,
      'bookingDate': bookingDate.toIso8601String(),
      'status': status,
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map, String id) {
    return Booking(
      bookingId: id,
      carId: map['carId'] as String? ?? '',
      customerId: map['customerId'] as String? ?? '',
      dealerId: map['dealerId'] as String? ?? '',
      bookingDate: DateTime.tryParse(map['bookingDate'] as String? ?? '') ?? DateTime.now(),
      status: map['status'] as String? ?? 'pending',
    );
  }
}