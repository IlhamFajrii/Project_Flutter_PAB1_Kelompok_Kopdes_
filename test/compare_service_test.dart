import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/data/car_catalog.dart';
import 'package:classic_car_catalog/services/compare_service.dart';

void main() {
  group('CompareService Business Logic Tests', () {
    late CompareService compareService;

    setUp(() {
      compareService = CompareService();
    });

    test('starts with 0 cars', () {
      expect(compareService.count, 0);
      expect(compareService.comparedCars, isEmpty);
      expect(compareService.isFull, isFalse);
    });

    test('adds up to 3 cars successfully', () {
      final car1 = CarCatalog.cars[0];
      final car2 = CarCatalog.cars[1];
      final car3 = CarCatalog.cars[2];

      final res1 = compareService.addCar(car1);
      expect(res1.success, isTrue);
      expect(compareService.count, 1);
      expect(compareService.isInCompare(car1.id), isTrue);

      final res2 = compareService.addCar(car2);
      expect(res2.success, isTrue);
      expect(compareService.count, 2);

      final res3 = compareService.addCar(car3);
      expect(res3.success, isTrue);
      expect(compareService.count, 3);
      expect(compareService.isFull, isTrue);
    });

    test('prevents adding the same car twice', () {
      final car1 = CarCatalog.cars[0];

      final res1 = compareService.addCar(car1);
      expect(res1.success, isTrue);

      final resDuplicate = compareService.addCar(car1);
      expect(resDuplicate.success, isFalse);
      expect(resDuplicate.errorMessageKey, 'compare_already_added');
      expect(compareService.count, 1);
    });

    test('rejects 4th car with clear error message', () {
      final car1 = CarCatalog.cars[0];
      final car2 = CarCatalog.cars[1];
      final car3 = CarCatalog.cars[2];
      final car4 = CarCatalog.cars[3];

      compareService.addCar(car1);
      compareService.addCar(car2);
      compareService.addCar(car3);
      expect(compareService.count, 3);

      final res4 = compareService.addCar(car4);
      expect(res4.success, isFalse);
      expect(res4.errorMessageKey, 'compare_max_reached');
      expect(compareService.count, 3);
    });

    test('removes car correctly', () {
      final car1 = CarCatalog.cars[0];
      final car2 = CarCatalog.cars[1];

      compareService.addCar(car1);
      compareService.addCar(car2);
      expect(compareService.count, 2);

      compareService.removeCar(car1.id);
      expect(compareService.count, 1);
      expect(compareService.isInCompare(car1.id), isFalse);
      expect(compareService.isInCompare(car2.id), isTrue);
    });

    test('clears all cars', () {
      compareService.addCar(CarCatalog.cars[0]);
      compareService.addCar(CarCatalog.cars[1]);
      compareService.clear();

      expect(compareService.count, 0);
      expect(compareService.comparedCars, isEmpty);
    });
  });
}

