import 'source_reference.dart';

class Car {
  final String id;
  final String name;
  final String brand;
  final int? productionYear;
  final String? countryOfOrigin;
  final String? mainImagePath;
  final List<String> galleryImagePaths;
  final int? engineCapacityCc;
  final String? transmission;
  final String? fuelType;
  final String? maxHorsepower;
  final double? collectorRating;
  final String? ratingRationale;
  final String? originalityStatus;
  final String? vehicleCondition;
  final String? estimatedPriceDisplay;
  final num? priceMin;
  final num? priceMax;
  final String? currencyCode;
  final String? priceReferenceDate;
  final String? priceSource;
  final String? shortHistory;
  final String? dimensions;
  final String? weight;
  final String? engineConfiguration;
  final List<SourceReference> informationSources;
  final List<SourceReference> photoSources;

  const Car({
    required this.id,
    required this.name,
    required this.brand,
    this.productionYear,
    this.countryOfOrigin,
    this.mainImagePath,
    this.galleryImagePaths = const [],
    this.engineCapacityCc,
    this.transmission,
    this.fuelType,
    this.maxHorsepower,
    this.collectorRating,
    this.ratingRationale,
    this.originalityStatus,
    this.vehicleCondition,
    this.estimatedPriceDisplay,
    this.priceMin,
    this.priceMax,
    this.currencyCode,
    this.priceReferenceDate,
    this.priceSource,
    this.shortHistory,
    this.dimensions,
    this.weight,
    this.engineConfiguration,
    this.informationSources = const [],
    this.photoSources = const [],
  });

  /// Returns all images starting with the main image (if present),
  /// followed by gallery images, without duplicates.
  List<String> get allImages {
    final list = <String>[];
    if (mainImagePath != null && mainImagePath!.isNotEmpty) {
      list.add(mainImagePath!);
    }
    for (final path in galleryImagePaths) {
      if (!list.contains(path)) {
        list.add(path);
      }
    }
    return list;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Car && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

