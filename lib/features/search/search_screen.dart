import 'package:flutter/material.dart';

import '../../data/car_catalog.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_card.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/transitions/page_transitions.dart';
import '../car_detail/car_detail_screen.dart';
import 'search_filter_state.dart';

class SearchScreen extends StatefulWidget {
  final LocalStorageService storageService;
  final CompareService compareService;
  final ValueChanged<int>? onNavigateToTab;

  const SearchScreen({
    super.key,
    required this.storageService,
    required this.compareService,
    this.onNavigateToTab,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _searchController;
  SearchFilterState _filterState = const SearchFilterState();
  late List<Car> _filteredCars;
  // Naik setiap filter/region/sort berubah: kartu dibangun ulang sehingga
  // animasi masuk bertahapnya diputar lagi (tidak saat mengetik).
  int _revealGen = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredCars = _filterState.apply(CarCatalog.cars);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setFilterState(SearchFilterState newState, {bool replay = true}) {
    setState(() {
      if (replay) _revealGen++;
      _filterState = newState;
      _filteredCars = newState.apply(CarCatalog.cars);
    });
  }

  void _onSearchChanged(String val) {
    _setFilterState(_filterState.copyWith(query: val), replay: false);
  }

  void _openFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _FilterBottomSheet(
          initialState: _filterState,
          onApply: (newState) {
            _setFilterState(newState);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final results = _filteredCars;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.text('nav_search')),
        centerTitle: true,
        actions: [
          // Filter button with count badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                tooltip: context.loc.text('search_filter_title'),
                onPressed: _openFilterBottomSheet,
              ),
              if (_filterState.hasActiveFilters)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: PopSwitcher(
                      child: Text(
                      '${_filterState.activeFiltersCount}',
                      key: ValueKey(_filterState.activeFiltersCount),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? AppTheme.obsidian : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: DotGridBackground(
        child: CustomScrollView(
          slivers: [
            // Page Intro Header (The Complete Archive)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Reveal(child: Text(
                      context.loc.text('the_complete_archive').toUpperCase(),
                      style: AppTheme.eyebrow(
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                    ),
                    const SizedBox(height: 6),
                    Reveal(index: 1, blur: true, child: Text(
                      context.loc.text('automobile_catalog'),
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 34,
                        fontWeight: FontWeight.w500,
                        height: 1.1,
                        color: isDark ? AppTheme.cream : AppTheme.obsidian,
                      ),
                    ),
                    ),
                    const SizedBox(height: 8),
                    Reveal(index: 2, child: Text(
                      context.loc.text('catalog_subtitle'),
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 14.5,
                        height: 1.4,
                        color: AppTheme.taupe,
                      ),
                    )),
                  ],
                ),
              ),
            ),

            // Search Bar & Filter Action Row
            SliverToBoxAdapter(
              child: Reveal(index: 3, child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: context.loc.text('search_placeholder'),
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Filters button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      onPressed: _openFilterBottomSheet,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: Text(
                        'FILTERS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: isDark ? AppTheme.cream : AppTheme.obsidian,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ),

            // Region Selector Row (All marques, European, Japanese, American)
            SliverToBoxAdapter(
              child: Reveal(index: 4, child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildRegionButton(
                        'All',
                        context.loc.text('all_marques'),
                        _filterState.selectedRegion == null ||
                            _filterState.selectedRegion == 'All',
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildRegionButton(
                        'Europe',
                        context.loc.text('region_europe'),
                        _filterState.selectedRegion == 'Europe',
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildRegionButton(
                        'Japan',
                        context.loc.text('region_japan'),
                        _filterState.selectedRegion == 'Japan',
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildRegionButton(
                        'USA',
                        context.loc.text('region_us'),
                        _filterState.selectedRegion == 'USA',
                        isDark,
                      ),
                    ],
                  ),
                ),
              )),
            ),

            // Result Count & Sorting Bar
            SliverToBoxAdapter(
              child: _buildResultAndSortBar(context, results.length, isDark),
            ),

            // Active Filters Chips (if any)
            if (_filterState.hasActiveFilters)
              SliverToBoxAdapter(
                child: Reveal(distance: 10, child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Clear All Action Chip
                        ActionChip(
                          avatar: const Icon(Icons.close, size: 14),
                          label: Text(
                            context.loc.text('clear_all_filters'),
                            style: const TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            _setFilterState(_filterState.resetFilters());
                          },
                        ),
                        const SizedBox(width: 6),
                        if (_filterState.selectedBrand != null)
                          _buildActiveChip(
                            'Brand: ${_filterState.selectedBrand}',
                            () => _setFilterState(
                              _filterState.copyWith(clearBrand: true),
                            ),
                          ),
                        if (_filterState.selectedCountry != null)
                          _buildActiveChip(
                            'Country: ${_filterState.selectedCountry}',
                            () => _setFilterState(
                              _filterState.copyWith(clearCountry: true),
                            ),
                          ),
                        if (_filterState.selectedRegion != null &&
                            _filterState.selectedRegion != 'All')
                          _buildActiveChip(
                            'Region: ${_filterState.selectedRegion}',
                            () => _setFilterState(
                              _filterState.copyWith(clearRegion: true),
                            ),
                          ),
                        if (_filterState.selectedFuel != null)
                          _buildActiveChip(
                            'Fuel: ${_filterState.selectedFuel}',
                            () => _setFilterState(
                              _filterState.copyWith(clearFuel: true),
                            ),
                          ),
                        if (_filterState.minYear != null ||
                            _filterState.maxYear != null)
                          _buildActiveChip(
                            'Year: ${_filterState.minYear ?? 1950}-${_filterState.maxYear ?? 1980}',
                            () => _setFilterState(
                              _filterState.copyWith(
                                clearMinYear: true,
                                clearMaxYear: true,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )),
              ),

            // Vehicle Cards List or Empty State
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: context.loc.text('search_empty_title'),
                  description: context.loc.text('search_empty_desc'),
                  actionLabel: context.loc.text('reset'),
                  onAction: () {
                    _searchController.clear();
                    _setFilterState(_filterState.resetAll());
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final car = results[index];
                    return ListenableBuilder(
                      listenable: Listenable.merge([
                        widget.storageService,
                        widget.compareService,
                      ]),
                      builder: (context, _) => CarCard(
                        key: ValueKey('$_revealGen-${car.id}'),
                        revealIndex: index < 4 ? index : 0,
                        car: car,
                        storageService: widget.storageService,
                        compareService: widget.compareService,
                        onTap: () {
                          Navigator.of(context).push(
                            AppPageRoute(
                              builder: (_) => CarDetailScreen(
                                car: car,
                                storageService: widget.storageService,
                                compareService: widget.compareService,
                                onBackToHome: () =>
                                    widget.onNavigateToTab?.call(0),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }, childCount: results.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegionButton(
    String value,
    String label,
    bool isSelected,
    bool isDark,
  ) {
    return Pressable(
      scale: 0.94,
      child: GestureDetector(
      onTap: () {
        _setFilterState(_filterState.copyWith(selectedRegion: value));
      },
      child: AnimatedContainer(
        duration: Motion.standard,
        curve: Motion.ease,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppTheme.gold : AppTheme.burgundy)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppTheme.gold : AppTheme.burgundy)
                : (isDark ? const Color(0x30C4A46A) : AppTheme.line),
            width: 1,
          ),
        ),
        child: AnimatedDefaultTextStyle(
          duration: Motion.standard,
          curve: Motion.ease,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.6,
            color: isSelected
                ? (isDark ? AppTheme.obsidian : Colors.white)
                : AppTheme.taupe,
          ),
          child: Text(label),
        ),
      ),
      ),
    );
  }

  Widget _buildResultAndSortBar(
    BuildContext context,
    int resultCount,
    bool isDark,
  ) {
    final borderColor = isDark ? const Color(0x25C4A46A) : AppTheme.line;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: borderColor, width: 1),
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              RollingNumber(
                value: resultCount,
                style: TextStyle(
                  fontFamily: AppTheme.serifFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.gold : AppTheme.obsidian,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                context.loc.text('automobiles_uppercase'),
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppTheme.taupe,
                ),
              ),
            ],
          ),

          // Sort dropdown
          Flexible(
            child: PopupMenuButton<SortOption>(
              initialValue: _filterState.sortOption,
              tooltip: context.loc.text('sort_by'),
              onSelected: (option) {
                _setFilterState(_filterState.copyWith(sortOption: option));
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.loc.text('sort_by_prefix'),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: AppTheme.taupe,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      _getSortLabel(context, _filterState.sortOption),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: isDark ? AppTheme.gold : AppTheme.burgundy,
                  ),
                ],
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: SortOption.nameAsc,
                  child: Text(context.loc.text('sort_name_asc')),
                ),
                PopupMenuItem(
                  value: SortOption.yearDesc,
                  child: Text(context.loc.text('sort_year_desc')),
                ),
                PopupMenuItem(
                  value: SortOption.yearAsc,
                  child: Text(context.loc.text('sort_year_asc')),
                ),
                PopupMenuItem(
                  value: SortOption.ratingDesc,
                  child: Text(context.loc.text('sort_rating_desc')),
                ),
                PopupMenuItem(
                  value: SortOption.ratingAsc,
                  child: Text(context.loc.text('sort_rating_asc')),
                ),
                PopupMenuItem(
                  value: SortOption.priceDesc,
                  child: Text(context.loc.text('sort_price_desc')),
                ),
                PopupMenuItem(
                  value: SortOption.priceAsc,
                  child: Text(context.loc.text('sort_price_asc')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveChip(String label, VoidCallback onDeleted) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        deleteIcon: const Icon(Icons.close, size: 14),
        onDeleted: onDeleted,
      ),
    );
  }

  String _getSortLabel(BuildContext context, SortOption option) {
    switch (option) {
      case SortOption.nameAsc:
        return 'Model (A-Z)';
      case SortOption.yearDesc:
        return context.loc.isId ? 'Tahun: Terbaru' : 'Year: Newest';
      case SortOption.yearAsc:
        return context.loc.isId ? 'Tahun: Tertua' : 'Year: Oldest';
      case SortOption.ratingDesc:
        return context.loc.isId ? 'Rating: Tertinggi' : 'Rating: High';
      case SortOption.ratingAsc:
        return context.loc.isId ? 'Rating: Terendah' : 'Rating: Low';
      case SortOption.priceDesc:
        return context.loc.isId ? 'Harga: Tertinggi' : 'Price: High';
      case SortOption.priceAsc:
        return context.loc.isId ? 'Harga: Terendah' : 'Price: Low';
    }
  }
}

// ---------------------------------------------------------------------
// Filter Bottom Sheet (Classique drawer style)
// ---------------------------------------------------------------------
class _FilterBottomSheet extends StatefulWidget {
  final SearchFilterState initialState;
  final ValueChanged<SearchFilterState> onApply;

  const _FilterBottomSheet({required this.initialState, required this.onApply});

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late String? _selectedBrand;
  late String? _selectedCountry;
  late String? _selectedFuel;
  late RangeValues _yearRange;
  late double _minEngineCc;
  late double _maxPriceUsd;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    _selectedBrand = widget.initialState.selectedBrand;
    _selectedCountry = widget.initialState.selectedCountry;
    _selectedFuel = widget.initialState.selectedFuel;
    _yearRange = RangeValues(
      (widget.initialState.minYear ?? 1950).toDouble(),
      (widget.initialState.maxYear ?? 1980).toDouble(),
    );
    _minEngineCc = (widget.initialState.minEngineCc ?? 1500).toDouble().clamp(
      1500,
      7000,
    );
    _maxPriceUsd = (widget.initialState.maxPriceUsd ?? 10000000)
        .toDouble()
        .clamp(50000, 10000000);
    _minRating = (widget.initialState.minRating ?? 4.0).clamp(4.0, 5.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final brands = CarCatalog.getAllBrands();
    final countries = CarCatalog.getAllCountries();
    final fuels = CarCatalog.getAllFuelTypes();

    final bg = isDark ? AppTheme.obsidian : AppTheme.cream;
    final line = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        border: Border(top: BorderSide(color: line, width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.loc.text('refine_collection').toUpperCase(),
                      style: AppTheme.eyebrow(
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.loc.text('filters_label'),
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppTheme.cream : AppTheme.obsidian,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Divider(color: line, height: 1),

          // Scrollable Filter Options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                // Manufacturer Dropdown
                _buildSectionTitle(
                  context.loc.text('filter_manufacturer'),
                  isDark,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedBrand,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(context.loc.text('all_brands')),
                    ),
                    ...brands.map(
                      (b) => DropdownMenuItem(value: b, child: Text(b)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedBrand = val),
                ),
                const SizedBox(height: 20),

                // Country of Origin Dropdown
                _buildSectionTitle(
                  context.loc.text('filter_country_origin'),
                  isDark,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedCountry,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(context.loc.text('all_countries')),
                    ),
                    ...countries.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedCountry = val),
                ),
                const SizedBox(height: 20),

                // Fuel Type Dropdown
                _buildSectionTitle(
                  context.loc.text('filter_fuel_type'),
                  isDark,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedFuel,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(context.loc.text('all_fuels')),
                    ),
                    ...fuels.map(
                      (f) => DropdownMenuItem(value: f, child: Text(f)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedFuel = val),
                ),
                const SizedBox(height: 24),

                // Production Year Range
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle(
                      context.loc.text('filter_year_range_title'),
                      isDark,
                    ),
                    Text(
                      '${_yearRange.start.round()} — ${_yearRange.end.round()}',
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: _yearRange,
                  min: 1950,
                  max: 1980,
                  divisions: 30,
                  activeColor: isDark ? AppTheme.gold : AppTheme.burgundy,
                  onChanged: (vals) => setState(() => _yearRange = vals),
                ),
                const SizedBox(height: 18),

                // Minimum Engine Capacity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle(
                      context.loc.text('filter_min_engine'),
                      isDark,
                    ),
                    Text(
                      '${_minEngineCc.round()} cc',
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _minEngineCc,
                  min: 1500,
                  max: 7000,
                  divisions: 55,
                  activeColor: isDark ? AppTheme.gold : AppTheme.burgundy,
                  onChanged: (val) => setState(() => _minEngineCc = val),
                ),
                const SizedBox(height: 18),

                // Minimum Rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle(
                      context.loc.text('filter_min_rating'),
                      isDark,
                    ),
                    Text(
                      '★ ${_minRating.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _minRating,
                  min: 4.0,
                  max: 5.0,
                  divisions: 10,
                  activeColor: AppTheme.gold,
                  onChanged: (val) => setState(() => _minRating = val),
                ),
                const SizedBox(height: 18),

                // Maximum Price USD
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle(
                      context.loc.text('filter_max_value'),
                      isDark,
                    ),
                    Text(
                      _maxPriceUsd >= 10000000
                          ? context.loc.text('no_limit')
                          : '\$${(_maxPriceUsd / 1000).round()}k USD',
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _maxPriceUsd,
                  min: 50000,
                  max: 10000000,
                  divisions: 50,
                  activeColor: isDark ? AppTheme.gold : AppTheme.burgundy,
                  onChanged: (val) => setState(() => _maxPriceUsd = val),
                ),
              ],
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: line, width: 1)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _selectedBrand = null;
                        _selectedCountry = null;
                        _selectedFuel = null;
                        _yearRange = const RangeValues(1950, 1980);
                        _minEngineCc = 1500;
                        _maxPriceUsd = 10000000;
                        _minRating = 4.0;
                      });
                    },
                    child: Text(context.loc.text('reset').toUpperCase()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      final updated = widget.initialState.copyWith(
                        selectedBrand: _selectedBrand,
                        clearBrand: _selectedBrand == null,
                        selectedCountry: _selectedCountry,
                        clearCountry: _selectedCountry == null,
                        selectedFuel: _selectedFuel,
                        clearFuel: _selectedFuel == null,
                        minYear: _yearRange.start.round() > 1950
                            ? _yearRange.start.round()
                            : null,
                        clearMinYear: _yearRange.start.round() <= 1950,
                        maxYear: _yearRange.end.round() < 1980
                            ? _yearRange.end.round()
                            : null,
                        clearMaxYear: _yearRange.end.round() >= 1980,
                        minEngineCc: _minEngineCc > 1500
                            ? _minEngineCc.round()
                            : null,
                        clearMinEngineCc: _minEngineCc <= 1500,
                        minRating: _minRating > 4.0 ? _minRating : null,
                        clearMinRating: _minRating <= 4.0,
                        maxPriceUsd: _maxPriceUsd < 10000000
                            ? _maxPriceUsd
                            : null,
                        clearMaxPriceUsd: _maxPriceUsd >= 10000000,
                      );
                      widget.onApply(updated);
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      context.loc.text('show_collection').toUpperCase(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: isDark ? AppTheme.gold : AppTheme.taupe,
      ),
    );
  }
}
