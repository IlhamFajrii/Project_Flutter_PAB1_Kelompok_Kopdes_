import 'package:flutter/material.dart';
import '../models/car.dart';

class CompareResult {
  final bool success;
  final String? errorMessageKey; // localization key or message

  const CompareResult({required this.success, this.errorMessageKey});
}

class CompareService extends ChangeNotifier {
  static const int maxCars = 3;
  final List<Car> _comparedCars = [];

  List<Car> get comparedCars => List.unmodifiable(_comparedCars);
  int get count => _comparedCars.length;
  bool get isFull => _comparedCars.length >= maxCars;

  bool isInCompare(String carId) {
    return _comparedCars.any((c) => c.id == carId);
  }

  CompareResult addCar(Car car) {
    if (isInCompare(car.id)) {
      return const CompareResult(
        success: false,
        errorMessageKey: 'compare_already_added',
      );
    }
    if (_comparedCars.length >= maxCars) {
      return const CompareResult(
        success: false,
        errorMessageKey: 'compare_max_reached',
      );
    }
    _comparedCars.add(car);
    notifyListeners();
    return const CompareResult(success: true);
  }

  void removeCar(String carId) {
    final index = _comparedCars.indexWhere((c) => c.id == carId);
    if (index != -1) {
      _comparedCars.removeAt(index);
      notifyListeners();
    }
  }

  void clear() {
    _comparedCars.clear();
    notifyListeners();
  }
}

