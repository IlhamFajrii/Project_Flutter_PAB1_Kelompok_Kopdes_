import 'package:flutter/material.dart';
import '../../data/car_catalog.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_card.dart';
import '../../shared/widgets/car_image_view.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/transitions/page_transitions.dart';
import '../car_detail/car_detail_screen.dart';
import '../compare/compare_screen.dart';

class HomeScreen extends StatefulWidget {
  final LocalStorageService storageService;
  final CompareService compareService;
  final ValueChanged<int>? onNavigateToTab;

  const HomeScreen({
    super.key,
    required this.storageService,
    required this.compareService,
    this.onNavigateToTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedBrandFilter;
  bool _precached = false;
  // Naik tiap filter merek berubah agar kartu memutar ulang animasi masuk.
  int _revealGen = 0;

  void _setBrand(String? brand) {
    if (brand == _selectedBrandFilter) return;
    setState(() {
      _selectedBrandFilter = brand;
      _revealGen++;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      final firstCar = CarCatalog.cars.firstOrNull;
      if (firstCar?.mainImagePath != null) {
        precacheImage(AssetImage(firstCar!.mainImagePath!), context);
      }
      precacheImage(
        const AssetImage('assets/images/placeholders/car_placeholder.png'),
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final displayedCars = _selectedBrandFilter == null
        ? CarCatalog.cars
        : CarCatalog.cars
            .where((c) => c.brand == _selectedBrandFilter)
            .toList();

    final allBrands = CarCatalog.getAllBrands();
    final featuredCar = CarCatalog.cars.first;

    return Scaffold(
      body: DotGridBackground(
        child: CustomScrollView(
          slivers: [
            // Classique Sticky App Bar
            SliverAppBar(
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: isDark
                  ? AppTheme.obsidian.withAlpha(245)
                  : AppTheme.cream.withAlpha(245),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IdleShimmer(
                    base: isDark ? AppTheme.cream : AppTheme.obsidian,
                    highlight: isDark ? AppTheme.goldLight : AppTheme.gold,
                    child: const Text(
                      'CLASSIQUE',
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4.5,
                        color: Colors.white, // hanya mask; warna asli dari IdleShimmer
                      ),
                    ),
                  ),
                  Text(
                    context.loc.text('app_title'),
                    style: const TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.8,
                      color: AppTheme.taupe,
                    ),
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                // Compare Badge Button
                ListenableBuilder(
                  listenable: widget.compareService,
                  builder: (context, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.compare_arrows_rounded),
                          tooltip: context.loc.text('compare_title'),
                          onPressed: () {
                            Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) => CompareScreen(
                                  compareService: widget.compareService,
                                  storageService: widget.storageService,
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                            top: 8,
                            right: 8,
                            child: AnimatedScale(
                              scale: widget.compareService.count > 0 ? 1 : 0,
                              duration: Motion.standard,
                              curve: Motion.spring,
                              child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppTheme.burgundy,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: PopSwitcher(
                                child: Text(
                                  '${widget.compareService.count}',
                                  key: ValueKey(widget.compareService.count),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),

                // Hero Section (Full width, dark obsidian backdrop)
                SliverToBoxAdapter(
                  child: _buildHeroSection(context, featuredCar),
                ),

                // Editorial Intro Section ("C" drop cap, quote, stats)
                SliverToBoxAdapter(
                  child: ScrollReveal(child: _buildEditorialIntro(context, isDark)),
                ),

                // Grand Touring Featured Section
                SliverToBoxAdapter(
                  child: ScrollReveal(child: _buildGrandTouringSection(context, isDark)),
                ),

                // Section Heading: Recently Acquired
                SliverToBoxAdapter(
                  child: ScrollReveal(child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.loc.text('new_to_archive').toUpperCase(),
                          style: AppTheme.eyebrow(
                            color: isDark ? AppTheme.gold : AppTheme.burgundy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                context.loc.text('recently_acquired'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTheme.serifFont,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w500,
                                  color:
                                      isDark ? AppTheme.cream : AppTheme.obsidian,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (widget.onNavigateToTab != null)
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: () => widget.onNavigateToTab!(1),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      context.loc
                                          .text('explore_catalog')
                                          .toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.2,
                                        color: isDark
                                            ? AppTheme.gold
                                            : AppTheme.burgundy,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward,
                                      size: 13,
                                      color: isDark
                                          ? AppTheme.gold
                                          : AppTheme.burgundy,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  )),
                ),

                // Brand Filter Chips
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(context.loc.text('all_brands')),
                            selected: _selectedBrandFilter == null,
                            onSelected: (_) => _setBrand(null),
                          ),
                        ),
                        ...allBrands.map((b) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(b),
                              selected: _selectedBrandFilter == b,
                              onSelected: (selected) =>
                                  _setBrand(selected ? b : null),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 12),
                ),

                // List of Vehicle Cards
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final car = displayedCars[index];
                        return ListenableBuilder(
                          listenable: Listenable.merge(
                              [widget.storageService, widget.compareService]),
                          builder: (context, _) => CarCard(
                            key: ValueKey('$_revealGen-${car.id}'),
                            revealIndex: _revealGen == 0 ? 0 : index.clamp(0, 3),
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
                      },
                      childCount: displayedCars.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
  }

  // 1. Hero Banner Component
  Widget _buildHeroSection(BuildContext context, Car featuredCar) {
    return Container(
      width: double.infinity,
      color: AppTheme.obsidian,
      child: Stack(
        children: [
          // Background Car Image
          // Ambient: Ken Burns sangat pelan + parallax saat di-scroll.
          Positioned.fill(
            child: Parallax(
              factor: 0.22,
              child: KenBurns(
                child: CarImageView(
                  imagePath: featuredCar.mainImagePath,
                  fit: BoxFit.cover,
                  semanticLabel: featuredCar.name,
                ),
              ),
            ),
          ),

          // Veil Dark Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xB015100F),
                    Color(0xD015100F),
                    Color(0xF515100F),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          // Hero Content
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Issue / Curator Badge
                Reveal(distance: 12, child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.loc.text('curators_selection').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: Colors.white70,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 1,
                      height: 10,
                      color: AppTheme.gold,
                    ),
                    Text(
                      context.loc.text('issue_number'),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: AppTheme.gold,
                      ),
                    ),
                  ],
                )),

                const SizedBox(height: 28),

                // Gold Eyebrow
                Reveal(index: 1, distance: 12, child: Text(
                  '${featuredCar.productionYear} · ${featuredCar.brand} ${featuredCar.name}'
                      .toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                    color: AppTheme.gold,
                  ),
                )),

                const SizedBox(height: 8),

                // Big Headline Serif: blur -> fokus (hero moment)
                Reveal(index: 2, blur: true, distance: 36, child: Text(
                  context.loc.text('legends_never_fade'),
                  style: const TextStyle(
                    fontFamily: AppTheme.serifFont,
                    fontSize: 44,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.05,
                  ),
                )),

                const SizedBox(height: 14),

                // Description
                Reveal(index: 4, child: Text(
                  context.loc.text('legends_subtitle'),
                  style: const TextStyle(
                    fontFamily: AppTheme.serifFont,
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.white70,
                  ),
                )),

                const SizedBox(height: 24),

                // CTA Button
                Reveal(index: 5, child: Pressable(scale: 0.95, child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.burgundy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  onPressed: () {
                    if (widget.onNavigateToTab != null) {
                      widget.onNavigateToTab!(1);
                    } else {
                      Navigator.of(context).push(
                        AppPageRoute(
                          builder: (_) => CarDetailScreen(
                            car: featuredCar,
                            storageService: widget.storageService,
                            compareService: widget.compareService,
                            onBackToHome: () =>
                                widget.onNavigateToTab?.call(0),
                          ),
                        ),
                      );
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.loc.text('explore_collection').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Editorial Intro Component
  Widget _buildEditorialIntro(BuildContext context, bool isDark) {
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large Drop Cap "C"
              RevealItem(index: 0, child: Text(
                'C',
                style: TextStyle(
                  fontFamily: AppTheme.serifFont,
                  fontSize: 76,
                  fontWeight: FontWeight.w500,
                  height: 0.8,
                  color: AppTheme.gold.withAlpha(200),
                ),
              )),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.loc.text('the_private_collection').toUpperCase(),
                      style: AppTheme.eyebrow(
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.loc.text('private_collection_quote'),
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                        color: isDark ? AppTheme.cream : AppTheme.obsidian,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Stats Row (Dynamic from CarCatalog)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              RevealItem(index: 2, child: _buildStatItem(CarCatalog.totalCars, 0, context.loc.text('stats_automobiles'), isDark)),
              Container(width: 1, height: 32, color: borderColor),
              RevealItem(index: 3, child: _buildStatItem(CarCatalog.totalCountries, 0, context.loc.text('stats_countries'), isDark)),
              Container(width: 1, height: 32, color: borderColor),
              RevealItem(index: 4, child: _buildStatItem(CarCatalog.earliestYear, CarCatalog.earliestYear + 40, context.loc.text('stats_earliest'), isDark)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(int count, int from, String label, bool isDark) {
    return Column(
      children: [
        CountUp(
          value: count,
          from: from,
          style: TextStyle(
            fontFamily: AppTheme.serifFont,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.gold : AppTheme.obsidian,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppTheme.taupe,
          ),
        ),
      ],
    );
  }

  // 3. Grand Touring Featured Section
  Widget _buildGrandTouringSection(BuildContext context, bool isDark) {
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;
    // Find Mercedes or second car for showcase
    final tourerCar = CarCatalog.cars.length > 1
        ? CarCatalog.cars[1]
        : CarCatalog.cars.first;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('handpicked_eyebrow').toUpperCase(),
            style: AppTheme.eyebrow(
              color: isDark ? AppTheme.gold : AppTheme.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.loc.text('grand_touring_collection'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 16),

          // Feature Card
          RevealItem(index: 2, child: Pressable(child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                AppPageRoute(
                  builder: (_) => CarDetailScreen(
                    car: tourerCar,
                    storageService: widget.storageService,
                    compareService: widget.compareService,
                    onBackToHome: () => widget.onNavigateToTab?.call(0),
                  ),
                ),
              );
            },
            child: Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.obsidian,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Parallax(
                    factor: 0.14,
                    child: CarImageView(
                      imagePath: tourerCar.mainImagePath,
                      fit: BoxFit.cover,
                      semanticLabel: tourerCar.name,
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0x70171110),
                          Color(0xE5171110),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 68,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.loc.text('the_continental_edit').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                            color: AppTheme.gold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${tourerCar.brand} ${tourerCar.name}',
                          style: const TextStyle(
                            fontFamily: AppTheme.serifFont,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white60, width: 1),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ))),

          const SizedBox(height: 16),

          // Editorial List Categories
          _buildCategoryListItem(
            3,
            '01',
            context.loc.text('cat_american_desc'),
            context.loc.text('cat_american_icons'),
            isDark,
            () => _setBrand('Ford'),
          ),
          _buildCategoryListItem(
            4,
            '02',
            context.loc.text('cat_italian_desc'),
            context.loc.text('cat_italian_sculpture'),
            isDark,
            () => _setBrand('Alfa Romeo'),
          ),
          _buildCategoryListItem(
            5,
            '03',
            context.loc.text('cat_german_desc'),
            context.loc.text('cat_german_engineering'),
            isDark,
            () => _setBrand('Mercedes-Benz'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryListItem(
    int revealIndex,
    String number,
    String tag,
    String title,
    bool isDark,
    VoidCallback onTap,
  ) {
    final borderColor = isDark ? const Color(0x25C4A46A) : const Color(0x18542D32);

    return RevealItem(index: revealIndex, child: Pressable(
      scale: 0.97,
      child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: borderColor)),
        ),
        child: Row(
          children: [
            Text(
              number,
              style: const TextStyle(
                fontFamily: AppTheme.serifFont,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.gold,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tag.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: AppTheme.taupe,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTheme.serifFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppTheme.cream : AppTheme.obsidian,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppTheme.taupe,
            ),
          ],
        ),
      ),
    ),
    ));
  }
}
