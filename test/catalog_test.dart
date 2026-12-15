import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/data/car_catalog.dart';
import 'package:classic_car_catalog/models/car.dart';

void main() {
  group('Car Catalog Dataset Integrity', () {
    test('contains at least 20 cars', () {
      expect(CarCatalog.cars.length, greaterThanOrEqualTo(20));
    });

    test('all car IDs are unique and non-empty', () {
      final ids = <String>{};
      for (final car in CarCatalog.cars) {
        expect(car.id.trim(), isNotEmpty);
        expect(ids.contains(car.id), isFalse,
            reason: 'Duplicate ID detected: ${car.id}');
        ids.add(car.id);
      }
    });

    test('all cars have valid name and brand', () {
      for (final car in CarCatalog.cars) {
        expect(car.name.trim(), isNotEmpty);
        expect(car.brand.trim(), isNotEmpty);
      }
    });

    test('production years are realistic classic era (e.g. 1900-2000)', () {
      for (final car in CarCatalog.cars) {
        if (car.productionYear != null) {
          expect(car.productionYear, greaterThanOrEqualTo(1900));
          expect(car.productionYear, lessThanOrEqualTo(2000));
        }
      }
    });

    test('ratings are within 0.0 to 5.0 range when present', () {
      for (final car in CarCatalog.cars) {
        if (car.collectorRating != null) {
          expect(car.collectorRating, greaterThanOrEqualTo(0.0));
          expect(car.collectorRating, lessThanOrEqualTo(5.0));
        }
      }
    });

    test('priceMin and priceMax are numbers and correctly ordered', () {
      for (final car in CarCatalog.cars) {
        if (car.priceMin != null && car.priceMax != null) {
          expect(car.priceMax!, greaterThanOrEqualTo(car.priceMin!));
        }
      }
    });

    test('all cars have information sources and photo sources', () {
      for (final car in CarCatalog.cars) {
        expect(car.informationSources, isNotEmpty,
            reason: 'Missing information source for ${car.name}');
        expect(car.photoSources, isNotEmpty,
            reason: 'Missing photo source for ${car.name}');
      }
    });

    test('all car main and gallery image assets exist on disk', () {
      for (final car in CarCatalog.cars) {
        expect(car.mainImagePath, isNotNull);
        expect(File(car.mainImagePath!).existsSync(), isTrue,
            reason: 'Missing main image asset: ${car.mainImagePath}');
        for (final img in car.galleryImagePaths) {
          expect(File(img).existsSync(), isTrue,
              reason: 'Missing gallery image asset: $img for ${car.name}');
        }
      }
    });

    test('getCarById returns correct car or null for non-existent', () {
      final mustang = CarCatalog.getCarById('ford_mustang_1965');
      expect(mustang, isNotNull);
      expect(mustang!.brand, 'Ford');

      final notFound = CarCatalog.getCarById('unknown_car_id_999');
      expect(notFound, isNull);
    });

    test('getCarById returns every catalog car in O(1) map lookup', () {
      for (final car in CarCatalog.cars) {
        final retrieved = CarCatalog.getCarById(car.id);
        expect(retrieved, isNotNull);
        expect(identical(retrieved, car), isTrue);
      }
    });

    test('dataset dynamic statistics match actual car catalog data', () {
      expect(CarCatalog.totalCars, CarCatalog.cars.length);
      expect(CarCatalog.totalCountries, CarCatalog.getAllCountries().length);

      final years = CarCatalog.cars
          .map((c) => c.productionYear)
          .whereType<int>()
          .toList();
      final minYear = years.reduce((a, b) => a < b ? a : b);
      expect(CarCatalog.earliestYear, minYear);
    });

    test('getAllBrands, getAllCountries, and getAllFuelTypes return unmodifiable lists', () {
      final brands = CarCatalog.getAllBrands();
      final countries = CarCatalog.getAllCountries();
      final fuelTypes = CarCatalog.getAllFuelTypes();

      expect(brands, isNotEmpty);
      expect(countries, isNotEmpty);
      expect(fuelTypes, isNotEmpty);

      expect(() => brands.add('FakeBrand'), throwsA(isA<UnsupportedError>()));
      expect(() => countries.add('FakeCountry'), throwsA(isA<UnsupportedError>()));
      expect(() => fuelTypes.add('FakeFuel'), throwsA(isA<UnsupportedError>()));
    });

    test('allImages getter aggregates main and gallery images without duplicates', () {
      const car = Car(
        id: 'test_car',
        name: 'Test',
        brand: 'TestBrand',
        mainImagePath: 'path/1.png',
        galleryImagePaths: ['path/1.png', 'path/2.png', 'path/3.png'],
      );
      expect(car.allImages, ['path/1.png', 'path/2.png', 'path/3.png']);
    });
  });
}

