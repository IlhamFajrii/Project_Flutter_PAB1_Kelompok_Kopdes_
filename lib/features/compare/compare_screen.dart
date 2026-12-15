import 'package:flutter/material.dart';
import '../../data/car_catalog.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_image_view.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/nullable_value_text.dart';
import '../../shared/transitions/page_transitions.dart';
import '../car_detail/car_detail_screen.dart';

class CompareScreen extends StatelessWidget {
  final CompareService compareService;
  final LocalStorageService storageService;

  const CompareScreen({
    super.key,
    required this.compareService,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }

    return ListenableBuilder(
      listenable: compareService,
      builder: (context, _) {
        final cars = compareService.comparedCars;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            handleBack();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: Navigator.of(context).canPop()
                  ? BackButton(
                      onPressed: handleBack,
                    )
                  : null,
              title: Text(context.loc.text('compare_title')),
              centerTitle: true,
            actions: [
              if (cars.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: context.loc.text('compare_clear_all'),
                  onPressed: () => compareService.clear(),
                ),
            ],
          ),
          body: DotGridBackground(
            child: cars.isEmpty
                ? EmptyStateView(
                    icon: Icons.compare_arrows_rounded,
                    title: context.loc.text('compare_empty_title'),
                    description: context.loc.text('compare_empty_desc'),
                    actionLabel: context.loc.text('compare_add_button'),
                    onAction: () => _showAddCarDialog(context),
                  )
                : Column(
                    children: [
                      // Banner bar
                      Reveal(child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF282120)
                              : AppTheme.ivory.withAlpha(120),
                          border: Border(
                            bottom: BorderSide(
                              color: isDark
                                  ? const Color(0x30C4A46A)
                                  : AppTheme.line,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.loc.text('compare_subtitle'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.taupe,
                                ),
                              ),
                            ),
                            if (cars.length < CompareService.maxCars)
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? AppTheme.gold
                                      : AppTheme.burgundy,
                                  foregroundColor: isDark
                                      ? AppTheme.obsidian
                                      : Colors.white,
                                  minimumSize: const Size(80, 36),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                icon: const Icon(Icons.add, size: 16),
                                label: Text(
                                  context.loc.text('compare_add_button').toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                onPressed: () => _showAddCarDialog(context),
                              ),
                          ],
                        ),
                      )),

                      // Scrollable Table
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Reveal(
                              index: 1,
                              child: _buildComparisonTable(context, cars, isDark),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    },
  );
}

  void _showAddCarDialog(BuildContext context) {
    if (compareService.isFull) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.loc.text('compare_max_reached')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final availableCars = CarCatalog.cars
        .where((c) => !compareService.isInCompare(c.id))
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final bg = isDark ? AppTheme.obsidian : AppTheme.cream;
        final line = isDark ? const Color(0x30C4A46A) : AppTheme.line;

        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: bg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
                border: Border(top: BorderSide(color: line, width: 1.5)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.loc.text('compare_select_dialog_title'),
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? AppTheme.cream : AppTheme.obsidian,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: line),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: availableCars.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: line),
                      itemBuilder: (context, index) {
                        final car = availableCars[index];
                        return ListTile(
                          leading: Container(
                            width: 56,
                            height: 40,
                            decoration: BoxDecoration(
                              border: Border.all(color: line),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: CarImageView(
                              imagePath: car.mainImagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            car.name,
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            '${car.brand} • ${car.productionYear ?? '-'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.taupe,
                            ),
                          ),
                          trailing: Icon(
                            Icons.add_circle_outline,
                            color: isDark ? AppTheme.gold : AppTheme.burgundy,
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            final res = compareService.addCar(car);
                            if (!res.success && res.errorMessageKey != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      context.loc.text(res.errorMessageKey!)),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildComparisonTable(
      BuildContext context, List<Car> cars, bool isDark) {
    const double labelColumnWidth = 140;
    const double carColumnWidth = 190;
    final tableBorderColor =
        isDark ? const Color(0x30C4A46A) : AppTheme.line;
    final headerBg = isDark
        ? const Color(0xFF282120)
        : AppTheme.paper;

    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: {
        0: const FixedColumnWidth(labelColumnWidth),
        for (int i = 0; i < cars.length; i++)
          i + 1: const FixedColumnWidth(carColumnWidth),
      },
      border: TableBorder.all(
        color: tableBorderColor,
        width: 1,
        borderRadius: BorderRadius.circular(2),
      ),
      children: [
        // Header Row: Photos & Remove Button
        TableRow(
          decoration: BoxDecoration(color: headerBg),
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                context.loc.text('table_vehicle'),
                style: const TextStyle(
                  fontFamily: AppTheme.serifFont,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            ...cars.map((car) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: tableBorderColor),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                AppPageRoute(
                                  builder: (_) => CarDetailScreen(
                                    car: car,
                                    storageService: storageService,
                                    compareService: compareService,
                                    onBackToHome: () => Navigator.of(context)
                                        .popUntil((route) => route.isFirst),
                                  ),
                                ),
                              );
                            },
                            child: CarImageView(
                              imagePath: car.mainImagePath,
                              height: 100,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                              tooltip: context.loc.text('remove_from_compare'),
                              onPressed: () => compareService.removeCar(car.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      car.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      car.brand,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.taupe,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),

        // Brand Row
        _buildRow(
          context.loc.text('brand'),
          cars.map((c) => c.brand).toList(),
          isDark,
        ),

        // Production Year Row
        _buildRow(
          context.loc.text('production_year'),
          cars.map((c) => c.productionYear?.toString()).toList(),
          isDark,
        ),

        // Country of Origin Row
        _buildRow(
          context.loc.text('country_origin'),
          cars.map((c) => c.countryOfOrigin).toList(),
          isDark,
        ),

        // Engine Capacity
        _buildRow(
          context.loc.text('engine_capacity'),
          cars
              .map((c) =>
                  c.engineCapacityCc != null ? '${c.engineCapacityCc} cc' : null)
              .toList(),
          isDark,
        ),

        // Power
        _buildRow(
          context.loc.text('max_power'),
          cars.map((c) => c.maxHorsepower).toList(),
          isDark,
        ),

        // Transmission
        _buildRow(
          context.loc.text('transmission'),
          cars.map((c) => c.transmission).toList(),
          isDark,
        ),

        // Fuel Type
        _buildRow(
          context.loc.text('fuel_type'),
          cars.map((c) => c.fuelType).toList(),
          isDark,
        ),

        // Engine Config
        _buildRow(
          context.loc.text('engine_config'),
          cars.map((c) => c.engineConfiguration).toList(),
          isDark,
        ),

        // Dimensions
        _buildRow(
          context.loc.text('dimensions'),
          cars.map((c) => c.dimensions).toList(),
          isDark,
        ),

        // Curb Weight
        _buildRow(
          context.loc.text('weight'),
          cars.map((c) => c.weight).toList(),
          isDark,
        ),

        // Condition
        _buildRow(
          context.loc.text('vehicle_condition'),
          cars.map((c) => c.vehicleCondition).toList(),
          isDark,
        ),

        // Originality
        _buildRow(
          context.loc.text('originality_status'),
          cars.map((c) => c.originalityStatus).toList(),
          isDark,
        ),

        // Editorial Rating
        _buildRow(
          context.loc.text('editorial_rating'),
          cars
              .map((c) => c.collectorRating != null
                  ? '★ ${c.collectorRating!.toStringAsFixed(1)}'
                  : null)
              .toList(),
          isDark,
        ),

        // Reference Price
        _buildRow(
          context.loc.text('estimated_price'),
          cars.map((c) => c.estimatedPriceDisplay).toList(),
          isDark,
        ),
      ],
    );
  }

  TableRow _buildRow(String label, List<String?> values, bool isDark) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.taupe,
            ),
          ),
        ),
        ...values.map((v) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: NullableValueText(
              value: v,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.serifFont,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.cream : AppTheme.obsidian,
              ),
            ),
          );
        }),
      ],
    );
  }
}
