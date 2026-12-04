import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  const Booking order = Booking(
    bookingNumber: 1004,
    summary: '2 x Tenet',
    total: 11.98,
    date: '01/01/2026 09:05',
  );

  test('New bookings omit database ids and convert to map', () {
    expect(order.id, isNull);
    expect(order.toMap(), <String, Object?>{
      'booking_number': 1004,
      'summary': '2 x Tenet',
      'total': 11.98,
      'date': '01/01/2026 09:05',
    });
  });

  test('A database map converts back into an order', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 4,
      'booking_number': 1020,
      'summary': '1 x Spider-Man: Into the Spider Verse',
      'total': 6.0,
      'date': '02/01/2026 10:20',
    };
    final Booking restored = Booking.fromMap(row);
    expect(restored.id, 4);
    expect(restored.bookingNumber, 1020);
    expect(restored.summary, '1 x Spider-Man: Into the Spider Verse');
    expect(restored.total, 6.0);
    expect(restored.date, '02/01/2026 10:20');
    expect(restored.toMap(), row);
  });

  test('Whole-number SQLite totals become doubles', () {
    final Map<String, Object?> row = order.toMap();
    row['total'] = 6;
    final Booking restored = Booking.fromMap(row);
    expect(restored.total, 6.0);
    expect(restored.total, isA<double>());
  });
}
