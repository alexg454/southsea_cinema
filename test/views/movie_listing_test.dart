import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

const Movie testMovie = Movie(
    id: 'test',
    name: 'Test Movie',
    ageRating: 'PG',
    description: 'Test description',
    price: 5.0,
    imagePath: 'assets/images/spider-man_itsv.jpg');

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  testWidgets('MovieListing shows quantity dropdown and Add to Basket button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MovieListing(movie: testMovie)),
    );

    expect(find.text('Test Movie'), findsOneWidget);
    expect(find.text('1'), findsAny);
    expect(find.text('Add to Order'), findsOneWidget);
  });

  testWidgets('Adding to basket records quantity and movie',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MovieListing(movie: testMovie)),
    );

    await tester.dragUntilVisible(find.byType(DropdownMenu<int>),
        find.byType(MovieListing), Offset(0, 100));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownMenu<int>));
    await tester.pump();
    await tester.tap(find.text('3').last);
    await tester.pump();

    await tester.tap(find.text('Add to Order'));
    await tester.pump();

    final List<BasketItem> items = BasketRepository.instance.getItems();
    expect(items.length, 1);

    final BasketItem added = items.first;
    expect(added.quantity, 3);
  });
}
