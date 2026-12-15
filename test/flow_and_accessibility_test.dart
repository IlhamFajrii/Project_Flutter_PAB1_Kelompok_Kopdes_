import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/app/localization.dart';
import 'package:classic_car_catalog/data/car_catalog.dart';
import 'package:classic_car_catalog/features/car_detail/car_detail_screen.dart';
import 'package:classic_car_catalog/features/car_detail/gallery_screen.dart';
import 'package:classic_car_catalog/features/compare/compare_screen.dart';
import 'package:classic_car_catalog/features/profile/profile_screen.dart';
import 'package:classic_car_catalog/services/compare_service.dart';
import 'package:classic_car_catalog/services/local_storage_service.dart';
import 'package:classic_car_catalog/shared/widgets/nullable_value_text.dart';

Widget createTestableWidget({
  required Widget child,
  Locale locale = const Locale('id'),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('id'), Locale('en')],
    localizationsDelegates: const [
      AppLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  group('NullableValueText & Data Availability', () {
    testWidgets('shows localized "Data belum tersedia" when null in ID locale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: const Scaffold(
            body: NullableValueText(value: null),
          ),
          locale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Data belum tersedia'), findsOneWidget);
    });

    testWidgets('shows localized "Data not available" when null in EN locale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: const Scaffold(
            body: NullableValueText(value: null),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Data not available'), findsOneWidget);
    });

    testWidgets('shows actual value with prefix and suffix when present',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: const Scaffold(
            body: NullableValueText(
              value: 4736,
              prefix: 'Engine: ',
              suffix: ' cc',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Engine: 4736 cc'), findsOneWidget);
    });
  });

  group('Car Detail Screen Flow Tests', () {
    testWidgets('renders all major sections and responds to favorites',
        (WidgetTester tester) async {
      final storage = LocalStorageService(null);
      final compare = CompareService();
      final car = CarCatalog.cars.first;

      await tester.pumpWidget(
        createTestableWidget(
          child: CarDetailScreen(
            car: car,
            storageService: storage,
            compareService: compare,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check title and sections
      expect(find.text(car.name), findsAtLeastNWidgets(1));
      expect(find.text(car.brand.toUpperCase()), findsAtLeastNWidgets(1));
      expect(find.text('Spesifikasi & Mekanikal'), findsOneWidget);
      expect(find.text('Identitas Kendaraan'), findsOneWidget);
      expect(find.text('Sejarah Singkat & Warisan'), findsOneWidget);

      // Tap favorite button in AppBar
      final favButton = find.byTooltip('Tambah ke Favorit');
      expect(favButton, findsOneWidget);
      await tester.tap(favButton);
      await tester.pumpAndSettle();

      expect(storage.isFavorite(car.id), isTrue);
    });
  });

  group('Gallery Screen Swipe & Fullscreen Tests', () {
    testWidgets('renders photo gallery with thumbnails and swipe support',
        (WidgetTester tester) async {
      final car = CarCatalog.cars.first;

      await tester.pumpWidget(
        createTestableWidget(
          child: GalleryScreen(car: car, initialIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      // Check photo counter text
      expect(find.text('Foto 1 dari ${car.allImages.length}'), findsOneWidget);

      // Verify InteractiveViewer is present for zoom
      expect(find.byType(InteractiveViewer), findsOneWidget);
    });
  });

  group('Compare Screen Table Flow Tests', () {
    testWidgets('displays empty state when no cars are added',
        (WidgetTester tester) async {
      final compare = CompareService();
      final storage = LocalStorageService(null);

      await tester.pumpWidget(
        createTestableWidget(
          child: CompareScreen(
            compareService: compare,
            storageService: storage,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Mobil Dibandingkan'), findsOneWidget);
    });

    testWidgets('displays comparison table when cars are added',
        (WidgetTester tester) async {
      final compare = CompareService();
      final storage = LocalStorageService(null);

      compare.addCar(CarCatalog.cars[0]);
      compare.addCar(CarCatalog.cars[1]);

      await tester.pumpWidget(
        createTestableWidget(
          child: CompareScreen(
            compareService: compare,
            storageService: storage,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Table), findsOneWidget);
      expect(find.text(CarCatalog.cars[0].name), findsOneWidget);
      expect(find.text(CarCatalog.cars[1].name), findsOneWidget);
    });
  });

  group('Profile Screen Validation & Persistence Tests', () {
    testWidgets('renders profile screen and initial collector details',
        (WidgetTester tester) async {
      final storage = LocalStorageService(null);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(storage.profileName), findsAtLeastNWidgets(1));
      expect(find.text('TERSIMPAN'), findsOneWidget);
      expect(find.text('JURNAL KOLEKTOR'), findsOneWidget);
    });

    testWidgets('validates required name field and invalid email pattern',
        (WidgetTester tester) async {
      final storage = LocalStorageService(null);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      // Clear name and enter invalid email
      final nameFields = find.byType(TextFormField);
      await tester.enterText(nameFields.first, '   ');
      await tester.enterText(nameFields.last, 'invalid-email-no-at');

      // Scroll to save button and tap
      final saveBtn = find.text('SIMPAN PERUBAHAN PROFIL');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Nama tidak boleh kosong atau hanya berisi spasi.'), findsOneWidget);
      expect(find.text('Format alamat email tidak valid.'), findsOneWidget);
    });

    testWidgets('updates collector profile successfully when valid',
        (WidgetTester tester) async {
      final storage = LocalStorageService(null);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      final nameFields = find.byType(TextFormField);
      await tester.enterText(nameFields.first, 'Alexander Hamilton');
      await tester.enterText(nameFields.last, 'alexander@classics.org');

      final saveBtn = find.text('SIMPAN PERUBAHAN PROFIL');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(storage.profileName, 'Alexander Hamilton');
      expect(storage.profileEmail, 'alexander@classics.org');
      expect(find.text('Profil berhasil diperbarui dan tersimpan lokal.'), findsOneWidget);
    });

    testWidgets('unfocuses text field when profile is saved',
        (WidgetTester tester) async {
      final storage = LocalStorageService(null);

      await tester.pumpWidget(
        createTestableWidget(
          child: ProfileScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      final nameField = find.byType(TextFormField).first;
      await tester.ensureVisible(nameField);
      await tester.tap(nameField);
      await tester.pumpAndSettle();
      expect(FocusScope.of(tester.element(nameField)).hasFocus, isTrue);

      final saveBtn = find.text('SIMPAN PERUBAHAN PROFIL');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      final editableFinder = find.descendant(of: nameField, matching: find.byType(EditableText));
      final EditableText editable = tester.widget(editableFinder);
      expect(editable.focusNode.hasFocus, isFalse);
    });
  });
}

