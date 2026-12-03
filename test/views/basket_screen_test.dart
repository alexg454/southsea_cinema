import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';

const Movie testMovie = Movie(
	id: 'test',
	name: 'Test Movie',
	ageRating: 'PG',
	description: 'Test description',
	price: 5.0,
	imagePath: 'assets/images/spider-man_itsv.jpg'
);

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  testWidgets('BasketScreen displays empty message when basket has no items', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('BasketScreen renders items and removes item when delete clicked', (WidgetTester tester) async {
    const BasketItem item = BasketItem(
      movie: testMovie, 
      quantity: 2
    );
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
}