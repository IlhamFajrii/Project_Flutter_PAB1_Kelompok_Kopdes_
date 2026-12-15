import '../../models/car.dart';

enum SortOption {
  nameAsc,
  yearDesc,
  yearAsc,
  ratingDesc,
  ratingAsc,
  priceDesc,
  priceAsc,
}

class SearchFilterState {
  final String query;
  final String? selectedBrand;
  final String? selectedCountry;
  final String? selectedRegion;
  final String? selectedFuel;
  final int? minYear;
  final int? maxYear;
  final int? minEngineCc;
  final int? maxEngineCc;
  final double? minRating;
  final num? maxPriceUsd;
  final SortOption sortOption;

  const SearchFilterState({
    this.query = '',
    this.selectedBrand,
    this.selectedCountry,
    this.selectedRegion,
    this.selectedFuel,
    this.minYear,
    this.maxYear,
    this.minEngineCc,
    this.maxEngineCc,
    this.minRating,
    this.maxPriceUsd,
    this.sortOption = SortOption.nameAsc,
  });

  bool get hasActiveFilters {
    return selectedBrand != null ||
        selectedCountry != null ||
        (selectedRegion != null && selectedRegion != 'All') ||
        selectedFuel != null ||
        minYear != null ||
        maxYear != null ||
        minEngineCc != null ||
        maxEngineCc != null ||
        minRating != null ||
        maxPriceUsd != null;
  }

  int get activeFiltersCount {
    int count = 0;
    if (selectedBrand != null) count++;
    if (selectedCountry != null) count++;
    if (selectedRegion != null && selectedRegion != 'All') count++;
    if (selectedFuel != null) count++;
    if (minYear != null || maxYear != null) count++;
    if (minEngineCc != null || maxEngineCc != null) count++;
    if (minRating != null) count++;
    if (maxPriceUsd != null) count++;
    return count;
  }

  SearchFilterState copyWith({
    String? query,
    String? selectedBrand,
    bool clearBrand = false,
    String? selectedCountry,
    bool clearCountry = false,
    String? selectedRegion,
    bool clearRegion = false,
    String? selectedFuel,
    bool clearFuel = false,
    int? minYear,
    bool clearMinYear = false,
    int? maxYear,
    bool clearMaxYear = false,
    int? minEngineCc,
    bool clearMinEngineCc = false,
    int? maxEngineCc,
    bool clearMaxEngineCc = false,
    double? minRating,
    bool clearMinRating = false,
    num? maxPriceUsd,
    bool clearMaxPriceUsd = false,
    SortOption? sortOption,
  }) {
    return SearchFilterState(
      query: query ?? this.query,
      selectedBrand:
          clearBrand ? null : (selectedBrand ?? this.selectedBrand),
      selectedCountry:
          clearCountry ? null : (selectedCountry ?? this.selectedCountry),
      selectedRegion:
          clearRegion ? null : (selectedRegion ?? this.selectedRegion),
      selectedFuel:
          clearFuel ? null : (selectedFuel ?? this.selectedFuel),
      minYear: clearMinYear ? null : (minYear ?? this.minYear),
      maxYear: clearMaxYear ? null : (maxYear ?? this.maxYear),
      minEngineCc:
          clearMinEngineCc ? null : (minEngineCc ?? this.minEngineCc),
      maxEngineCc:
          clearMaxEngineCc ? null : (maxEngineCc ?? this.maxEngineCc),
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      maxPriceUsd:
          clearMaxPriceUsd ? null : (maxPriceUsd ?? this.maxPriceUsd),
      sortOption: sortOption ?? this.sortOption,
    );
  }

  SearchFilterState resetFilters() {
    return SearchFilterState(
      query: query,
      sortOption: sortOption,
    );
  }

  SearchFilterState resetAll() {
    return const SearchFilterState();
  }

  List<Car> apply(List<Car> allCars) {
    final cleanQuery = query.trim().toLowerCase();
    final hasQuery = cleanQuery.isNotEmpty;
    final brandFilter = selectedBrand?.trim().toLowerCase();
    final hasBrand = brandFilter != null && brandFilter.isNotEmpty;
    final countryFilter = selectedCountry?.trim().toLowerCase();
    final hasCountry = countryFilter != null && countryFilter.isNotEmpty;
    final fuelFilter = selectedFuel?.trim().toLowerCase();
    final hasFuel = fuelFilter != null && fuelFilter.isNotEmpty;

    final filtered = allCars.where((car) {
      // 1. Text Search (query) across name and brand
      if (hasQuery) {
        final matchName = car.name.toLowerCase().contains(cleanQuery);
        final matchBrand = car.brand.toLowerCase().contains(cleanQuery);
        if (!matchName && !matchBrand) {
          return false;
        }
      }

      // 2. Filter: Brand
      if (hasBrand) {
        if (car.brand.toLowerCase() != brandFilter) {
          return false;
        }
      }

      // 3. Filter: Country
      if (hasCountry) {
        if (car.countryOfOrigin == null ||
            car.countryOfOrigin!.toLowerCase() != countryFilter) {
          return false;
        }
      }

      // 3b. Filter: Region (Europe, Japan, USA)
      if (selectedRegion != null &&
          selectedRegion!.isNotEmpty &&
          selectedRegion != 'All') {
        final c = (car.countryOfOrigin ?? '').toLowerCase();
        if (selectedRegion == 'Europe') {
          const europeCountries = ['jerman', 'inggris', 'italia', 'germany', 'united kingdom', 'italy'];
          if (!europeCountries.contains(c)) return false;
        } else if (selectedRegion == 'Japan') {
          const japanCountries = ['jepang', 'japan'];
          if (!japanCountries.contains(c)) return false;
        } else if (selectedRegion == 'USA') {
          const usaCountries = ['usa', 'united states', 'amerika serikat'];
          if (!usaCountries.contains(c)) return false;
        }
      }

      // 4. Filter: Fuel
      if (hasFuel) {
        if (car.fuelType == null ||
            car.fuelType!.toLowerCase() != fuelFilter) {
          return false;
        }
      }

      // 5. Filter: Year Range
      if (minYear != null) {
        if (car.productionYear == null || car.productionYear! < minYear!) {
          return false;
        }
      }
      if (maxYear != null) {
        if (car.productionYear == null || car.productionYear! > maxYear!) {
          return false;
        }
      }

      // 6. Filter: Engine Capacity
      if (minEngineCc != null) {
        if (car.engineCapacityCc == null ||
            car.engineCapacityCc! < minEngineCc!) {
          return false;
        }
      }
      if (maxEngineCc != null) {
        if (car.engineCapacityCc == null ||
            car.engineCapacityCc! > maxEngineCc!) {
          return false;
        }
      }

      // 7. Filter: Collector Rating
      if (minRating != null) {
        if (car.collectorRating == null ||
            car.collectorRating! < minRating!) {
          return false;
        }
      }

      // 8. Filter: Price Max (USD)
      if (maxPriceUsd != null) {
        if (car.priceMin == null ||
            car.currencyCode != 'USD' ||
            car.priceMin! > maxPriceUsd!) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sorting
    filtered.sort((a, b) {
      switch (sortOption) {
        case SortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());

        case SortOption.yearDesc:
          if (a.productionYear == null && b.productionYear == null) return 0;
          if (a.productionYear == null) return 1;
          if (b.productionYear == null) return -1;
          return b.productionYear!.compareTo(a.productionYear!);

        case SortOption.yearAsc:
          if (a.productionYear == null && b.productionYear == null) return 0;
          if (a.productionYear == null) return 1;
          if (b.productionYear == null) return -1;
          return a.productionYear!.compareTo(b.productionYear!);

        case SortOption.ratingDesc:
          if (a.collectorRating == null && b.collectorRating == null) return 0;
          if (a.collectorRating == null) return 1;
          if (b.collectorRating == null) return -1;
          return b.collectorRating!.compareTo(a.collectorRating!);

        case SortOption.ratingAsc:
          if (a.collectorRating == null && b.collectorRating == null) return 0;
          if (a.collectorRating == null) return 1;
          if (b.collectorRating == null) return -1;
          return a.collectorRating!.compareTo(b.collectorRating!);

        case SortOption.priceDesc:
          final priceA = (a.currencyCode == 'USD') ? a.priceMin : null;
          final priceB = (b.currencyCode == 'USD') ? b.priceMin : null;
          if (priceA == null && priceB == null) return 0;
          if (priceA == null) return 1;
          if (priceB == null) return -1;
          return priceB.compareTo(priceA);

        case SortOption.priceAsc:
          final priceA = (a.currencyCode == 'USD') ? a.priceMin : null;
          final priceB = (b.currencyCode == 'USD') ? b.priceMin : null;
          if (priceA == null && priceB == null) return 0;
          if (priceA == null) return 1;
          if (priceB == null) return -1;
          return priceA.compareTo(priceB);
      }
    });

    return filtered;
  }
}
