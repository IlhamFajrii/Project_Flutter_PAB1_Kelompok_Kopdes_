import 'package:flutter/material.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_card.dart';
import '../../shared/widgets/car_image_view.dart';
import '../../shared/transitions/page_transitions.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/nullable_value_text.dart';
import 'gallery_screen.dart';

class CarDetailScreen extends StatefulWidget {
  final Car car;
  final LocalStorageService storageService;
  final CompareService compareService;
  final VoidCallback? onBackToHome;

  const CarDetailScreen({
    super.key,
    required this.car,
    required this.storageService,
    required this.compareService,
    this.onBackToHome,
  });

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  int _selectedImageIndex = 0;

  void _handleBack() {
    widget.onBackToHome?.call();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _openGallery(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => GalleryScreen(
          car: widget.car,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _rowIndex = 0;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final car = widget.car;
    final images = car.allImages;
    final totalImages = images.isEmpty ? 1 : images.length;
    final currentImagePath =
        images.isNotEmpty ? images[_selectedImageIndex] : car.mainImagePath;

    return ListenableBuilder(
      listenable: Listenable.merge(
          [widget.storageService, widget.compareService]),
      builder: (context, _) {
        final isFav = widget.storageService.isFavorite(car.id);
        final isCompared = widget.compareService.isInCompare(car.id);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _handleBack();
          },
          child: Scaffold(
            body: DotGridBackground(
              child: CustomScrollView(
                slivers: [
                  // Top Silver App Bar with Hero Image
                  SliverAppBar(
                    expandedHeight: 320,
                    pinned: true,
                    stretch: true,
                    backgroundColor:
                        isDark ? AppTheme.obsidian : AppTheme.cream,
                    foregroundColor:
                        isDark ? AppTheme.cream : AppTheme.obsidian,
                    leading: Navigator.of(context).canPop()
                        ? BackButton(
                            onPressed: _handleBack,
                          )
                        : null,
                    title: Text(
                    car.name,
                    style: TextStyle(
                      fontFamily: AppTheme.serifFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  actions: [
                    // Favorite Action
                    IconButton(
                      icon: LikeBurst(
                        active: isFav,
                        color: AppTheme.burgundy,
                        child: PopSwitcher(
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFav),
                            color: isFav ? AppTheme.burgundy : null,
                          ),
                        ),
                      ),
                      tooltip: isFav
                          ? context.loc.text('remove_from_favorites')
                          : context.loc.text('add_to_favorites'),
                      onPressed: () {
                        Motion.haptic();
                        widget.storageService.toggleFavorite(car.id);
                      },
                    ),
                    // Gallery shortcut
                    IconButton(
                      icon: const Icon(Icons.photo_library_outlined),
                      tooltip: context.loc.text('open_gallery', {
                        'count': '${car.allImages.length}',
                      }),
                      onPressed: () => _openGallery(context, _selectedImageIndex),
                    ),
                  ],
                  // Tarik ke bawah: gambar membesar + blur halus (stretch iOS).
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.blurBackground,
                    ],
                    background: GestureDetector(
                      onTap: () => _openGallery(context, _selectedImageIndex),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Hero dari gambar kartu; ganti thumbnail = crossfade
                          // + zoom-out lembut.
                          Hero(
                            tag: CarCard.heroTag(car.id),
                            child: AnimatedSwitcher(
                              duration: Motion.slow,
                              switchInCurve: Motion.ease,
                              switchOutCurve: Curves.easeIn,
                              layoutBuilder: (current, previous) => Stack(
                                fit: StackFit.expand,
                                children: [...previous, ?current],
                              ),
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: ScaleTransition(
                                  scale: Tween(begin: 1.06, end: 1.0).animate(a),
                                  child: child,
                                ),
                              ),
                              child: CarImageView(
                                key: ValueKey(currentImagePath),
                                imagePath: currentImagePath,
                                cacheWidth: 1080,
                                fit: BoxFit.cover,
                                semanticLabel: '${car.brand} ${car.name}',
                              ),
                            ),
                          ),

                          // Dark gradient overlay at bottom
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 100,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Color(0xE015100F),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Image counter (bottom left)
                          Positioned(
                            bottom: 16,
                            left: 20,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(160),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: AnimatedSwitcher(
                                duration: Motion.quick,
                                child: Text(
                                key: ValueKey(_selectedImageIndex),
                                '${(_selectedImageIndex + 1).toString().padLeft(2, '0')} / ${totalImages.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: Colors.white,
                                ),
                              ),
                              ),
                            ),
                          ),

                          // Tap to view gallery cue (bottom right)
                          Positioned(
                            bottom: 16,
                            right: 20,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(180),
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: AppTheme.gold,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    context.loc.text('view_gallery').toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 13,
                                    color: AppTheme.gold,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Thumbnail Rail (below hero image)
                if (images.length > 1)
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      color: isDark ? AppTheme.obsidian : AppTheme.cream,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(images.length, (idx) {
                            final isSelected = idx == _selectedImageIndex;
                            final labels = [
                              'Front',
                              'Side Profile',
                              'Rear',
                              'Interior'
                            ];
                            final label = idx < labels.length
                                ? labels[idx]
                                : 'View ${idx + 1}';

                            return Reveal(
                              index: idx,
                              distance: 12,
                              child: Pressable(
                              scale: 0.93,
                              child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedImageIndex = idx;
                                });
                              },
                              child: AnimatedContainer(
                                duration: Motion.standard,
                                curve: Motion.ease,
                                width: 82,
                                height: 68,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.gold
                                        : (isDark
                                            ? const Color(0x30C4A46A)
                                            : AppTheme.line),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: CarImageView(
                                        imagePath: images[idx],
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: Motion.standard,
                                      curve: Motion.ease,
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 3),
                                      color: isSelected
                                          ? AppTheme.gold
                                          : (isDark
                                              ? const Color(0xFF282120)
                                              : AppTheme.paper),
                                      child: Text(
                                        label.toUpperCase(),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 7.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: isSelected
                                              ? AppTheme.obsidian
                                              : AppTheme.taupe,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )));
                          }),
                        ),
                      ),
                    ),
                  ),

                // Detail Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Header (Brand, Year, Model Name)
                        ScrollReveal(child: _buildTitleHeader(context, isDark, isFav)),

                        const SizedBox(height: 24),

                        // Figma Price Panel (Obsidian luxury card)
                        ScrollReveal(child: _buildPricePanel(context, isDark, isFav, isCompared)),

                        const SizedBox(height: 28),

                        // Heritage Section
                        ScrollReveal(child: _buildHeritageSection(context, isDark)),

                        const SizedBox(height: 28),

                        // Specifications Grid
                        ScrollReveal(child: _buildSpecificationsSection(context, isDark)),

                        const SizedBox(height: 28),

                        // Identity Section
                        ScrollReveal(child: _buildIdentitySection(context, isDark)),

                        const SizedBox(height: 28),

                        // Condition & Originality Section
                        ScrollReveal(child: _buildConditionSection(context, isDark)),

                        const SizedBox(height: 28),

                        // Reference Price & Auction Section
                        ScrollReveal(child: _buildPriceReferenceSection(context, isDark)),

                        const SizedBox(height: 28),

                        // Dimensions & Weight
                        ScrollReveal(child: _buildDimensionsSection(context, isDark)),

                        const SizedBox(height: 28),

                        // Sources & Licenses
                        ScrollReveal(child: _buildSourcesSection(context, isDark)),
                      ],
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

  // 1. Title Header
  Widget _buildTitleHeader(BuildContext context, bool isDark, bool isFav) {
    final car = widget.car;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      car.brand.toUpperCase(),
                      style: AppTheme.eyebrow(
                        color: isDark ? AppTheme.gold : AppTheme.burgundy,
                      ),
                    ),
                    if (car.countryOfOrigin != null) ...[
                      Text(
                        ' · ${car.countryOfOrigin!}',
                        style: AppTheme.eyebrow(
                          color: AppTheme.taupe,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Matching numbers badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.forest.withAlpha(25),
                border: Border.all(
                  color: AppTheme.forest.withAlpha(120),
                  width: 0.8,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                context.loc.text('matching_numbers').toUpperCase(),
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppTheme.forest,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Year in italics + Model Name
        RichText(
          text: TextSpan(
            children: [
              if (car.productionYear != null)
                TextSpan(
                  text: '${car.productionYear} ',
                  style: TextStyle(
                    fontFamily: AppTheme.serifFont,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                    fontSize: 32,
                    color: AppTheme.gold,
                  ),
                ),
              TextSpan(
                text: car.name,
                style: TextStyle(
                  fontFamily: AppTheme.serifFont,
                  fontWeight: FontWeight.w500,
                  fontSize: 32,
                  color: isDark ? AppTheme.cream : AppTheme.obsidian,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Rating row
        if (car.collectorRating != null)
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 16, color: AppTheme.gold),
              const SizedBox(width: 4),
              Text(
                car.collectorRating!.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.loc.text('collector_rating').toUpperCase(),
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: AppTheme.taupe,
                ),
              ),
            ],
          ),
      ],
    );
  }

  // 2. Figma Price Panel (Obsidian box)
  Widget _buildPricePanel(
      BuildContext context, bool isDark, bool isFav, bool isCompared) {
    final car = widget.car;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.obsidian,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: const Color(0x35C4A46A), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('estimated_collector_value').toUpperCase(),
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            car.estimatedPriceDisplay ??
                context.loc.text('data_not_available'),
            style: const TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 30,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            context.loc.text('indicative_range'),
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.taupe,
            ),
          ),

          const SizedBox(height: 16),
          // Gold rule line
          const GrowLine(color: Color(0x60C4A46A)),
          const SizedBox(height: 16),

          // DL List
          _buildPanelRow(
            context.loc.text('originality_status').toUpperCase(),
            car.originalityStatus ?? 'Full Original',
          ),
          const SizedBox(height: 8),
          _buildPanelRow(
            context.loc.text('vehicle_condition').toUpperCase(),
            car.vehicleCondition ?? 'Concours',
          ),
          const SizedBox(height: 8),
          _buildPanelRow(
            context.loc.text('availability').toUpperCase(),
            context.loc.text('private_collection_status'),
          ),

          const SizedBox(height: 20),

          // Primary Gold Save Button
          Pressable(child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: AppTheme.obsidian,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            onPressed: () {
              Motion.haptic();
              widget.storageService.toggleFavorite(car.id);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LikeBurst(
                  active: isFav,
                  color: AppTheme.burgundy,
                  child: PopSwitcher(
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      key: ValueKey(isFav),
                      size: 16,
                      color: AppTheme.obsidian,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: Motion.quick,
                  child: Text(
                    (isFav
                            ? context.loc.text('saved_to_collection')
                            : context.loc.text('add_to_favorites'))
                        .toUpperCase(),
                    key: ValueKey(isFav),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          )),

          const SizedBox(height: 10),

          // Outlined Compare Button
          Pressable(child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white38, width: 1),
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            onPressed: () {
              Motion.haptic();
              if (isCompared) {
                widget.compareService.removeCar(car.id);
              } else {
                final res = widget.compareService.addCar(car);
                if (!res.success && res.errorMessageKey != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.loc.text(res.errorMessageKey!)),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PopSwitcher(
                  child: Icon(
                    isCompared
                        ? Icons.check_circle_outline
                        : Icons.compare_arrows,
                    key: ValueKey(isCompared),
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  (isCompared
                          ? context.loc.text('remove_from_compare')
                          : context.loc.text('add_to_compare'))
                      .toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildPanelRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppTheme.taupe,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.ivory,
            ),
          ),
        ),
      ],
    );
  }

  // 3. Heritage Section
  Widget _buildHeritageSection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('heritage').toUpperCase(),
            style: AppTheme.eyebrow(
              color: isDark ? AppTheme.gold : AppTheme.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          // Heading satisfies test: 'Sejarah Singkat & Warisan'
          Text(
            context.loc.text('section_history'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            car.shortHistory ?? context.loc.text('data_not_available'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 15,
              height: 1.7,
              color: isDark ? const Color(0xFFD6CBC3) : const Color(0xFF4A423E),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.loc.text('educational_disclaimer'),
            style: const TextStyle(
              fontSize: 9,
              color: AppTheme.taupe,
            ),
          ),
        ],
      ),
    );
  }

  // 4. Specifications Grid Section
  Widget _buildSpecificationsSection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    final specs = [
      [context.loc.text('engine_capacity'), car.engineCapacityCc != null ? '${car.engineCapacityCc} cc' : null],
      [context.loc.text('max_power'), car.maxHorsepower],
      [context.loc.text('transmission'), car.transmission],
      [context.loc.text('fuel_type'), car.fuelType],
      [context.loc.text('engine_config'), car.engineConfiguration],
      [context.loc.text('country_origin'), car.countryOfOrigin],
    ];

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('technical_composition').toUpperCase(),
            style: AppTheme.eyebrow(
              color: isDark ? AppTheme.gold : AppTheme.burgundy,
            ),
          ),
          const SizedBox(height: 6),
          // Heading satisfies test: 'Spesifikasi & Mekanikal'
          Text(
            context.loc.text('section_specs'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 16),

          // Grid 2 Columns
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: specs.length,
            itemBuilder: (context, idx) {
              final label = specs[idx][0]!;
              final val = specs[idx][1];

              return RevealItem(index: idx + 2, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2B2423) : AppTheme.paper,
                  border: Border.all(color: borderColor, width: 1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppTheme.taupe,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: NullableValueText(
                          value: val,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.serifFont,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppTheme.cream : AppTheme.obsidian,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ));
            },
          ),
        ],
      ),
    );
  }

  // 5. Identity Section
  Widget _buildIdentitySection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('section_identity'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(context.loc.text('brand'), car.brand, isDark),
          _buildDetailRow(context.loc.text('model_name'), car.name, isDark),
          _buildDetailRow(
            context.loc.text('production_year'),
            car.productionYear?.toString(),
            isDark,
          ),
          _buildDetailRow(
            context.loc.text('country_origin'),
            car.countryOfOrigin,
            isDark,
          ),
        ],
      ),
    );
  }

  // 6. Condition Section
  Widget _buildConditionSection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('section_condition'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            context.loc.text('originality_status'),
            car.originalityStatus,
            isDark,
          ),
          _buildDetailRow(
            context.loc.text('vehicle_condition'),
            car.vehicleCondition,
            isDark,
          ),
        ],
      ),
    );
  }

  // 7. Price Reference Section
  Widget _buildPriceReferenceSection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('section_price'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            context.loc.text('estimated_price'),
            car.estimatedPriceDisplay,
            isDark,
          ),
          _buildDetailRow(
            context.loc.text('price_source'),
            car.priceSource,
            isDark,
          ),
          _buildDetailRow(
            context.loc.text('price_reference_date'),
            car.priceReferenceDate,
            isDark,
          ),
          const SizedBox(height: 8),
          Text(
            context.loc.text('price_disclaimer'),
            style: const TextStyle(
              fontSize: 9,
              fontStyle: FontStyle.italic,
              color: AppTheme.taupe,
            ),
          ),
        ],
      ),
    );
  }

  // 8. Dimensions Section
  Widget _buildDimensionsSection(BuildContext context, bool isDark) {
    final car = widget.car;
    final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.loc.text('section_dimensions'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            context.loc.text('dimensions'),
            car.dimensions,
            isDark,
          ),
          _buildDetailRow(
            context.loc.text('weight'),
            car.weight,
            isDark,
          ),
        ],
      ),
    );
  }

  // 9. Sources Section
  Widget _buildSourcesSection(BuildContext context, bool isDark) {
    final car = widget.car;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.loc.text('section_sources'),
          style: TextStyle(
            fontFamily: AppTheme.serifFont,
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: isDark ? AppTheme.cream : AppTheme.obsidian,
          ),
        ),
        const SizedBox(height: 12),
        if (car.informationSources.isNotEmpty)
          ...car.informationSources.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppTheme.gold)),
                  Expanded(
                    child: Text(
                      '${s.title}${s.publisher != null ? ' (${s.publisher})' : ''}: ${s.url ?? ''}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.taupe,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          const NullableValueText(value: null),
        if (car.photoSources.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            context.loc.text('section_photo_sources'),
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.cream : AppTheme.obsidian,
            ),
          ),
          const SizedBox(height: 8),
          ...car.photoSources.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppTheme.gold)),
                  Expanded(
                    child: Text(
                      '${p.title}${p.publisher != null ? ' (${p.publisher})' : ''}${p.license != null ? ' — ${p.license}' : ''}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.taupe,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  int _rowIndex = 0;

  Widget _buildDetailRow(String label, dynamic value, bool isDark) {
    return RevealItem(index: (_rowIndex++ % 4) + 1, child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.taupe,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: NullableValueText(
              value: value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.cream : AppTheme.obsidian,
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
