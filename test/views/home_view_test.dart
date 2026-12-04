import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/views/settings_screen.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    rootBundle.clear();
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

  testWidgets('MenuScreen shows the sandwich list and NavDrawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeView()));
    await tester.pumpAndSettle();

    expect(find.byType(MovieCard), findsWidgets);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
  });

  testWidgets('Tapping the NavDrawer allows navigation to the basket',
      (WidgetTester tester) async {
    await tester.pumpWidget(
        MaterialApp(initialRoute: '/', routes: <String, WidgetBuilder>{
      '/': (BuildContext context) {
        return const HomeView();
      },
      '/basket': (BuildContext context) {
        return const BasketScreen();
      }
    }));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pump();

    expect(find.text('My Basket'), findsOneWidget);

    await tester.dragUntilVisible(
        find.text('My Basket'), find.byType(HomeView), Offset(0, 50));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();

    expect(find.byType(BasketScreen), findsOneWidget);
  });

  testWidgets('Tapping the NavDrawer allows navigation to the settings screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
        MaterialApp(initialRoute: '/', routes: <String, WidgetBuilder>{
      '/': (BuildContext context) {
        return const HomeView();
      },
      '/settings': (BuildContext context) {
        return const SettingsScreen();
      }
    }));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pump();

    expect(find.text('My Settings'), findsOneWidget);

    await tester.dragUntilVisible(
        find.text('My Settings'), find.byType(HomeView), Offset(0, 50));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('Tapping BOOK NOW allows navigation to a movie listing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeView()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BOOK NOW').first);
    await tester.pumpAndSettle();

    expect(find.byType(MovieListing), findsOneWidget);
  });
}
