import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/data/car_catalog.dart';
import 'package:classic_car_catalog/features/search/search_filter_state.dart';
import 'package:classic_car_catalog/models/car.dart';

void main() {
  final cars = CarCatalog.cars;

  group('Search Engine Tests', () {
    test('searches by model name case-insensitively', () {
      const state = SearchFilterState(query: 'mustang');
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      expect(results.any((c) => c.id == 'ford_mustang_1965'), isTrue);
    });

    test('searches by brand name partially and uppercase', () {
      const state = SearchFilterState(query: 'PORSCHE');
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      expect(results.every((c) => c.brand.toLowerCase().contains('porsche')), isTrue);
    });

    test('returns empty list for non-matching query', () {
      const state = SearchFilterState(query: 'CyberpunkTesla2077');
      final results = state.apply(cars);
      expect(results, isEmpty);
    });
  });

  group('Filter Engine Tests', () {
    test('filters by brand alone', () {
      const state = SearchFilterState(selectedBrand: 'Ferrari');
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      expect(results.every((c) => c.brand == 'Ferrari'), isTrue);
    });

    test('filters by country of origin', () {
      const state = SearchFilterState(selectedCountry: 'Jepang');
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      expect(results.every((c) => c.countryOfOrigin == 'Jepang'), isTrue);
    });

    test('filters by production year range', () {
      const state = SearchFilterState(minYear: 1960, maxYear: 1965);
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      for (final car in results) {
        expect(car.productionYear, isNotNull);
        expect(car.productionYear!, greaterThanOrEqualTo(1960));
        expect(car.productionYear!, lessThanOrEqualTo(1965));
      }
    });

    test('filters by minimum engine capacity', () {
      const state = SearchFilterState(minEngineCc: 4000);
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      for (final car in results) {
        expect(car.engineCapacityCc, isNotNull);
        expect(car.engineCapacityCc!, greaterThanOrEqualTo(4000));
      }
    });

    test('filters by minimum collector rating', () {
      const state = SearchFilterState(minRating: 4.8);
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      for (final car in results) {
        expect(car.collectorRating, isNotNull);
        expect(car.collectorRating!, greaterThanOrEqualTo(4.8));
      }
    });

    test('combined filters use AND logic', () {
      const state = SearchFilterState(
        selectedCountry: 'USA',
        minEngineCc: 5000,
      );
      final results = state.apply(cars);
      expect(results, isNotEmpty);
      for (final car in results) {
        expect(car.countryOfOrigin, 'USA');
        expect(car.engineCapacityCc!, greaterThanOrEqualTo(5000));
      }
    });

    test('empty / null attributes do NOT match filters requiring values', () {
      const testCarWithoutYear = Car(
        id: 'mystery_classic',
        name: 'Mystery Classic',
        brand: 'Mystery',
        productionYear: null,
      );
      final testList = [testCarWithoutYear];

      const stateWithYear = SearchFilterState(minYear: 1950, maxYear: 1990);
      final results = stateWithYear.apply(testList);
      expect(results, isEmpty, reason: 'Cars with null year must not match year filter');
    });

    test('filters by region correctly (Europe, Japan, USA)', () {
      const europeState = SearchFilterState(selectedRegion: 'Europe');
      final europeResults = europeState.apply(cars);
      expect(europeResults, isNotEmpty);
      for (final car in europeResults) {
        expect(['jerman', 'inggris', 'italia'], contains(car.countryOfOrigin?.toLowerCase()));
      }

      const japanState = SearchFilterState(selectedRegion: 'Japan');
      final japanResults = japanState.apply(cars);
      expect(japanResults, isNotEmpty);
      for (final car in japanResults) {
        expect(car.countryOfOrigin?.toLowerCase(), 'jepang');
      }

      const usaState = SearchFilterState(selectedRegion: 'USA');
      final usaResults = usaState.apply(cars);
      expect(usaResults, isNotEmpty);
      for (final car in usaResults) {
        expect(car.countryOfOrigin?.toLowerCase(), 'usa');
      }
    });

    test('full year boundary range (1950 to 1980) includes all classic cars', () {
      const fullRangeState = SearchFilterState(minYear: 1950, maxYear: 1980);
      final results = fullRangeState.apply(cars);
      expect(results.length, cars.where((c) => c.productionYear != null).length);
    });

    test('resetFilters clears filter parameters while preserving query', () {
      const state = SearchFilterState(
        query: 'corvette',
        selectedBrand: 'Chevrolet',
        minYear: 1960,
      );
      final reset = state.resetFilters();
      expect(reset.query, 'corvette');
      expect(reset.selectedBrand, isNull);
      expect(reset.minYear, isNull);
      expect(reset.hasActiveFilters, isFalse);
    });
  });

  group('Sorting Engine Tests', () {
    test('sorts by Name Ascending (A-Z)', () {
      const state = SearchFilterState(sortOption: SortOption.nameAsc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final current = results[i].name.toLowerCase();
        final next = results[i + 1].name.toLowerCase();
        expect(current.compareTo(next), lessThanOrEqualTo(0));
      }
    });

    test('sorts by Year Descending (Newest first)', () {
      const state = SearchFilterState(sortOption: SortOption.yearDesc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final y1 = results[i].productionYear;
        final y2 = results[i + 1].productionYear;
        if (y1 != null && y2 != null) {
          expect(y1, greaterThanOrEqualTo(y2));
        }
      }
    });

    test('sorts by Year Ascending (Oldest first)', () {
      const state = SearchFilterState(sortOption: SortOption.yearAsc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final y1 = results[i].productionYear;
        final y2 = results[i + 1].productionYear;
        if (y1 != null && y2 != null) {
          expect(y1, lessThanOrEqualTo(y2));
        }
      }
    });

    test('sorts by Rating Descending (Highest first)', () {
      const state = SearchFilterState(sortOption: SortOption.ratingDesc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final r1 = results[i].collectorRating;
        final r2 = results[i + 1].collectorRating;
        if (r1 != null && r2 != null) {
          expect(r1, greaterThanOrEqualTo(r2));
        }
      }
    });

    test('sorts by Rating Ascending (Lowest first)', () {
      const state = SearchFilterState(sortOption: SortOption.ratingAsc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final r1 = results[i].collectorRating;
        final r2 = results[i + 1].collectorRating;
        if (r1 != null && r2 != null) {
          expect(r1, lessThanOrEqualTo(r2));
        }
      }
    });

    test('sorts by Price Descending (Highest first) in same currency', () {
      const state = SearchFilterState(sortOption: SortOption.priceDesc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final p1 = results[i].priceMin;
        final p2 = results[i + 1].priceMin;
        if (p1 != null && p2 != null) {
          expect(p1, greaterThanOrEqualTo(p2));
        }
      }
    });

    test('sorts by Price Ascending (Lowest first) in same currency', () {
      const state = SearchFilterState(sortOption: SortOption.priceAsc);
      final results = state.apply(cars);
      for (int i = 0; i < results.length - 1; i++) {
        final p1 = results[i].priceMin;
        final p2 = results[i + 1].priceMin;
        if (p1 != null && p2 != null) {
          expect(p1, lessThanOrEqualTo(p2));
        }
      }
    });
  });
}

