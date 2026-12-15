import 'package:flutter/material.dart';
import '../../data/car_catalog.dart';
import '../../models/car.dart';
import '../../services/compare_service.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_card.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/transitions/page_transitions.dart';
import '../car_detail/car_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final LocalStorageService storageService;
  final CompareService compareService;
  final ValueChanged<int>? onNavigateToTab;

  const FavoritesScreen({
    super.key,
    required this.storageService,
    required this.compareService,
    this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: Listenable.merge([storageService, compareService]),
      builder: (context, _) {
        final favoriteIds = storageService.favoriteIds;
        final favoriteCars = favoriteIds
            .map((id) => CarCatalog.getCarById(id))
            .whereType<Car>()
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(context.loc.text('favorites_title')),
            centerTitle: true,
          ),
          body: DotGridBackground(
            child: CustomScrollView(
              slivers: [
                // Editorial Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(child: Text(
                          context.loc.text('your_private_selection').toUpperCase(),
                          style: AppTheme.eyebrow(
                            color: isDark ? AppTheme.gold : AppTheme.burgundy,
                          ),
                        )),
                        const SizedBox(height: 6),
                        Reveal(index: 1, blur: true, child: Text(
                          context.loc.text('saved_automobiles'),
                          style: TextStyle(
                            fontFamily: AppTheme.serifFont,
                            fontSize: 34,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppTheme.cream : AppTheme.obsidian,
                          ),
                        )),
                        const SizedBox(height: 8),
                        Reveal(index: 2, child: Text(
                          context.loc.text('saved_automobiles_desc'),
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

                // Result Bar
                if (favoriteCars.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: isDark
                                ? const Color(0x25C4A46A)
                                : AppTheme.line,
                            width: 1,
                          ),
                          bottom: BorderSide(
                            color: isDark
                                ? const Color(0x25C4A46A)
                                : AppTheme.line,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          RollingNumber(
                            value: favoriteCars.length,
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppTheme.gold : AppTheme.obsidian,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.loc.text('saved_automobiles_uppercase'),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.5,
                              color: AppTheme.taupe,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Vehicle Grid / List or Empty State
                if (favoriteCars.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.favorite_border_rounded,
                      eyebrow: context.loc.text('your_private_selection'),
                      title: context.loc.text('favorites_empty_title'),
                      description: context.loc.text('favorites_empty_desc'),
                      actionLabel: context.loc.text('explore_the_catalog'),
                      onAction: () {
                        if (onNavigateToTab != null) {
                          onNavigateToTab!(1);
                        }
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final car = favoriteCars[index];
                          return CarCard(
                            key: ValueKey(car.id),
                            revealIndex: index < 4 ? index : 0,
                            car: car,
                            storageService: storageService,
                            compareService: compareService,
                            onTap: () {
                              Navigator.of(context).push(
                                AppPageRoute(
                                  builder: (_) => CarDetailScreen(
                                    car: car,
                                    storageService: storageService,
                                    compareService: compareService,
                                    onBackToHome: () =>
                                        onNavigateToTab?.call(0),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: favoriteCars.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
