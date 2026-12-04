import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Movie testMovie = Movie(
    id: 'test',
    name: 'Test Movie',
    ageRating: 'PG',
    description: 'Test description',
    price: 5.0,
    imagePath: 'assets/images/spider-man_itsv.jpg');

void main() {
  setUp(() async {
    BasketRepository.instance.clear();

    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets('BasketScreen displays empty message when basket has no items', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('BasketScreen renders items and removes item when delete clicked',
      (WidgetTester tester) async {
    const BasketItem item = BasketItem(movie: testMovie, quantity: 2);
    BasketRepository.instance.addItem(item);

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

    expect(find.text('Your basket'), findsOneWidget);
    expect(find.text('2 x Test Movie'), findsOneWidget);
    expect(find.text('£10.00'), findsWidgets);
    expect(find.text('CHECKOUT'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
  });

  testWidgets('Checkout saves the booking and clears the basket', (
    WidgetTester tester,
  ) async {
    BasketRepository.instance
        .addItem(const BasketItem(movie: testMovie, quantity: 3));
    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CHECKOUT'));
    await tester.pumpAndSettle();

    final List<Booking>? bookings = await tester.runAsync(() async {
      return await CinemaDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);
    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1001);
      expect(bookings[0].summary, '3 x Test Movie');
      expect(bookings[0].total, 19.0);
    }
    expect(BasketRepository.instance.getItems(), isEmpty);
  });
}
