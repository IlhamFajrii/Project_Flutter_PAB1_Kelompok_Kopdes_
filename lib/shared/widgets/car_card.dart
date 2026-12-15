import 'package:flutter/material.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import 'car_image_view.dart';
import 'motion.dart';

class CarCard extends StatelessWidget {
  final Car car;
  final VoidCallback onTap;
  final LocalStorageService storageService;
  final CompareService compareService;

  /// Urutan muncul (stagger) untuk kartu yang tampil di layar pertama.
  final int revealIndex;

  const CarCard({
    super.key,
    required this.car,
    required this.onTap,
    required this.storageService,
    required this.compareService,
    this.revealIndex = 0,
  });

  /// Tag Hero bersama antara gambar kartu dan header detail.
  static Object heroTag(String carId) => 'car-image-$carId';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFav = storageService.isFavorite(car.id);
    final isCompared = compareService.isInCompare(car.id);

    final cardBg = isDark ? const Color(0xFF2B2423) : AppTheme.paper;
    final borderColor = isDark ? const Color(0x35C4A46A) : const Color(0x22542D32);
    final badgeBg = isDark ? const Color(0xFF211B1A) : AppTheme.cream;
    final metaColor = isDark ? AppTheme.goldLight : AppTheme.burgundy;

    return Reveal(
      index: revealIndex,
      child: Pressable(
      child: RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: cardBg,
          border: Border.all(color: borderColor, width: 1),
          borderRadius: BorderRadius.circular(2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 30 : 12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle Image + Badges
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: Hero(
                        tag: heroTag(car.id),
                        child: Parallax(
                          factor: 0.08,
                          child: CarImageView(
                            imagePath: car.mainImagePath,
                            cacheWidth: 800,
                            fit: BoxFit.cover,
                            semanticLabel: '${car.brand} ${car.name}',
                          ),
                        ),
                      ),
                    ),

                  // Top gradient shadow for subtle depth
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 48,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(80),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Year Badge (bottom left of image)
                  if (car.productionYear != null)
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        color: badgeBg,
                        child: Text(
                          '${car.productionYear}',
                          style: TextStyle(
                            fontFamily: AppTheme.serifFont,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            letterSpacing: 1.0,
                            color: isDark ? AppTheme.gold : AppTheme.obsidian,
                          ),
                        ),
                      ),
                    ),

                  // Glass Favorite Button (top right with accessible >=48dp touch target)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      child: LikeBurst(
                        active: isFav,
                        color: AppTheme.goldLight,
                        child: AnimatedContainer(
                        duration: Motion.standard,
                        curve: Motion.ease,
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isFav
                              ? AppTheme.burgundy
                              : Colors.black.withAlpha(120),
                          border: Border.all(
                            color: Colors.white.withAlpha(60),
                            width: 0.8,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: PopSwitcher(
                              child: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                key: ValueKey(isFav),
                                color: isFav ? AppTheme.ivory : Colors.white,
                                size: 18,
                              ),
                            ),
                            tooltip: isFav
                                ? context.loc.text('remove_from_favorites')
                                : context.loc.text('add_to_favorites'),
                            onPressed: () {
                              Motion.haptic();
                              storageService.toggleFavorite(car.id);
                            },
                          ),
                        ),
                      ),
                      ),
                    ),
                  ),
                ],
              ),

              // Vehicle Card Body
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Meta row: Maker & Rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          car.brand.toUpperCase(),
                          style: TextStyle(
                            color: metaColor,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                          ),
                        ),
                        if (car.collectorRating != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppTheme.gold,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                car.collectorRating!.toStringAsFixed(1),
                                style: TextStyle(
                                  color: AppTheme.gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Car Model Name (Serif)
                    Text(
                      car.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.serifFont,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppTheme.cream : AppTheme.obsidian,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Card Footer: Country, Price & Compare
                    Container(
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: isDark
                                ? const Color(0x25C4A46A)
                                : const Color(0x20542D32),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Country
                          Text(
                            car.countryOfOrigin ?? '',
                            style: const TextStyle(
                              color: AppTheme.taupe,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Price
                          if (car.estimatedPriceDisplay != null)
                            Expanded(
                              child: Text(
                                car.estimatedPriceDisplay!,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isDark ? AppTheme.cream : AppTheme.obsidian,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Compare action button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(2),
                          onTap: () {
                            Motion.haptic();
                            if (isCompared) {
                              compareService.removeCar(car.id);
                            } else {
                              final res = compareService.addCar(car);
                              if (!res.success && res.errorMessageKey != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        context.loc.text(res.errorMessageKey!)),
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PopSwitcher(
                                  child: Icon(
                                    isCompared
                                        ? Icons.check_box_outlined
                                        : Icons.compare_arrows_rounded,
                                    key: ValueKey(isCompared),
                                    size: 15,
                                    color: isCompared
                                        ? (isDark ? AppTheme.gold : AppTheme.burgundy)
                                        : AppTheme.taupe,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isCompared
                                      ? context.loc.text('remove_from_compare')
                                      : context.loc.text('add_to_compare'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                    color: isCompared
                                        ? (isDark
                                            ? AppTheme.gold
                                            : AppTheme.burgundy)
                                        : AppTheme.taupe,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: AppTheme.taupe.withAlpha(180),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    ),
    ),
    );
  }
}
