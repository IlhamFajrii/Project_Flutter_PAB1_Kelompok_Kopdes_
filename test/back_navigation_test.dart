import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/app/app.dart';
import 'package:classic_car_catalog/data/car_catalog.dart';
import 'package:classic_car_catalog/features/car_detail/car_detail_screen.dart';
import 'package:classic_car_catalog/features/car_detail/gallery_screen.dart';
import 'package:classic_car_catalog/features/compare/compare_screen.dart';
import 'package:classic_car_catalog/services/compare_service.dart';
import 'package:classic_car_catalog/services/local_storage_service.dart';
import 'package:classic_car_catalog/shared/widgets/car_card.dart';

void main() {
  late LocalStorageService storageService;
  late CompareService compareService;

  setUp(() {
    storageService = LocalStorageService(null);
    compareService = CompareService();
  });

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildApp() {
    return ClassicCarApp(
      storageService: storageService,
      compareService: compareService,
    );
  }

  group('Requirement 3 & 4: Tab System Back Navigation', () {
    testWidgets('system back on Search tab navigates to Home without exiting',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Tap on Search tab (index 1)
      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();

      // Verify we are on Search screen (Search TextField exists)
      expect(find.byType(TextField), findsOneWidget);

      // Simulate Android system back button
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue); // Handled by PopScope, did not exit
      await tester.pumpAndSettle();

      // Verify we are back on Home screen (CLASSIQUE wordmark visible)
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('system back on Favorites tab navigates to Home without exiting',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Tap on Favorites tab (index 2)
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      // Verify we are on Favorites screen
      expect(find.text('Favorit'), findsAtLeastNWidgets(1));

      // Simulate Android system back button
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      // Verify we are back on Home
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('system back on Profile tab navigates to Home without exiting',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Tap on Profile tab (index 3)
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      // Verify we are on Profile screen
      expect(find.text('JURNAL KOLEKTOR'), findsOneWidget);

      // Simulate Android system back button
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      // Verify we are back on Home
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('system back on Home follows normal exit and does not show blank screen',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Verify on Home
      expect(find.text('CLASSIQUE'), findsOneWidget);

      // Simulate Android system back button on Home
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isFalse); // Normal app exit behavior
      await tester.pumpAndSettle();

      // Home screen is still rendered and not blank
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });
  });

  group('Requirement 2, 5 & 7: Detail & Subpage Back Navigation', () {
    testWidgets('AppBar Back on CarDetailScreen (from Home) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Scroll down on Home so CarCard is centered in viewport
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CarCard).first);
      await tester.pumpAndSettle();

      // Verify detail screen is displayed
      expect(find.byType(CarDetailScreen), findsOneWidget);

      // Tap AppBar back button
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Verify back on Home
      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('System Back on CarDetailScreen (from Home) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CarCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsOneWidget);

      // System back
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('AppBar Back on CarDetailScreen (from Search tab) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Go to Search tab
      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();

      // Tap first car from search results
      await tester.tap(find.byType(CarCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsOneWidget);

      // Tap AppBar back button
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Must return to Home (Requirement 2 & Acceptance Criteria)
      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('System Back on CarDetailScreen (from Search tab) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CarCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsOneWidget);

      // System back
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('AppBar Back on CarDetailScreen (from Favorites tab) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      final firstCar = CarCatalog.cars.first;
      storageService.toggleFavorite(firstCar.id);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Go to Favorites tab
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      // Tap the favorite car card
      final carCard = find.byType(CarCard).first;
      await tester.tap(carCard);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsOneWidget);

      // Tap AppBar back
      final backButton = find.byType(BackButton);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('System Back on CarDetailScreen (from Favorites tab) returns to Home',
        (tester) async {
      setPhoneSize(tester);
      final firstCar = CarCatalog.cars.first;
      storageService.toggleFavorite(firstCar.id);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      final carCard = find.byType(CarCard).first;
      await tester.tap(carCard);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsOneWidget);

      // System back
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('AppBar and System Back on CompareScreen return to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Open compare from Home AppBar icon
      final compareIcon = find.byIcon(Icons.compare_arrows_rounded).first;
      await tester.tap(compareIcon);
      await tester.pumpAndSettle();

      expect(find.byType(CompareScreen), findsOneWidget);

      // Tap AppBar back button
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(CompareScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);

      // Open compare again and test system back
      await tester.tap(find.byIcon(Icons.compare_arrows_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(CompareScreen), findsOneWidget);

      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(CompareScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });

    testWidgets('Nested GalleryScreen pops back to CarDetailScreen, then back returns to Home',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CarCard).first);
      await tester.pumpAndSettle();

      // Open gallery from shortcut
      await tester.tap(find.byIcon(Icons.photo_library_outlined));
      await tester.pumpAndSettle();

      // Verify gallery is open
      expect(find.byType(GalleryScreen), findsOneWidget);

      // System back inside GalleryScreen closes gallery
      final didPopGallery = await tester.binding.handlePopRoute();
      expect(didPopGallery, isTrue);
      await tester.pumpAndSettle();

      // Now back on CarDetailScreen
      expect(find.byType(GalleryScreen), findsNothing);
      expect(find.byType(CarDetailScreen), findsOneWidget);

      // Next back on CarDetailScreen returns to Home
      final didPopDetail = await tester.binding.handlePopRoute();
      expect(didPopDetail, isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(CarDetailScreen), findsNothing);
      expect(find.text('CLASSIQUE'), findsOneWidget);
    });
  });

  group('Requirement 6: Preservation of State and Unsaved Changes', () {
    testWidgets('Profile form unsaved input is preserved when navigating tabs and back',
        (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Go to Profile tab
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      // Enter unsaved name
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'Vintage Connoisseur');
      await tester.pumpAndSettle();

      // System back takes user to Home
      final didPop = await tester.binding.handlePopRoute();
      expect(didPop, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('CLASSIQUE'), findsOneWidget);

      // Return to Profile tab
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      // Verify text was preserved!
      expect(find.text('Vintage Connoisseur'), findsOneWidget);
    });
  });
}
