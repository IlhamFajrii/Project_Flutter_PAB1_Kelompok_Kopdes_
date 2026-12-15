import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../services/compare_service.dart';
import '../services/local_storage_service.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/search/search_screen.dart';
import '../features/splash/splash_screen.dart';
import '../shared/widgets/motion.dart';
import 'localization.dart';
import 'theme.dart';

class ClassicCarApp extends StatelessWidget {
  final LocalStorageService storageService;
  final CompareService compareService;
  final bool showSplash;

  const ClassicCarApp({
    super.key,
    required this.storageService,
    required this.compareService,
    this.showSplash = false, // default false agar widget test tidak menunggu splash
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storageService,
      child: MainNavigationShell(
        storageService: storageService,
        compareService: compareService,
      ),
      builder: (context, child) {
        return MaterialApp(
          title: 'Classic Archive',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: storageService.themeMode,
          locale: storageService.locale,
          supportedLocales: const [
            Locale('id'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: showSplash ? SplashGate(child: child!) : child,
        );
      },
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final LocalStorageService storageService;
  final CompareService compareService;

  const MainNavigationShell({
    super.key,
    required this.storageService,
    required this.compareService,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onTabSelected(0);
      },
      child: Scaffold(
        body: _TabTransitionView(
          currentIndex: _currentIndex,
          duration: const Duration(milliseconds: 380),
          children: [
            HomeScreen(
              storageService: widget.storageService,
              compareService: widget.compareService,
              onNavigateToTab: _onTabSelected,
            ),
            SearchScreen(
              storageService: widget.storageService,
              compareService: widget.compareService,
              onNavigateToTab: _onTabSelected,
            ),
            FavoritesScreen(
              storageService: widget.storageService,
              compareService: widget.compareService,
              onNavigateToTab: _onTabSelected,
            ),
            ProfileScreen(
              storageService: widget.storageService,
              onNavigateToTab: _onTabSelected,
            ),
          ],
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: widget.storageService,
          builder: (context, _) {
            final favCount = widget.storageService.favoriteIds.length;

            return Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark ? const Color(0x30C4A46A) : AppTheme.line,
                    width: 1,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                animationDuration: const Duration(milliseconds: 360),
                onDestinationSelected: _onTabSelected,
                destinations: [
                  NavigationDestination(
                    icon: _AnimatedNavIcon(
                      icon: const Icon(Icons.home_outlined),
                      isSelected: _currentIndex == 0,
                    ),
                    selectedIcon: _AnimatedNavIcon(
                      icon: const Icon(Icons.home_rounded),
                      isSelected: _currentIndex == 0,
                    ),
                    label: context.loc.text('nav_home'),
                  ),
                  NavigationDestination(
                    icon: _AnimatedNavIcon(
                      icon: const Icon(Icons.directions_car_outlined),
                      isSelected: _currentIndex == 1,
                    ),
                    selectedIcon: _AnimatedNavIcon(
                      icon: const Icon(Icons.directions_car_rounded),
                      isSelected: _currentIndex == 1,
                    ),
                    label: context.loc.text('nav_search'),
                  ),
                  NavigationDestination(
                    icon: favCount > 0
                        ? Badge(
                            label: PopSwitcher(
                              child: Text('$favCount', key: ValueKey(favCount)),
                            ),
                            backgroundColor: AppTheme.burgundy,
                            child: _AnimatedNavIcon(
                              icon: const Icon(Icons.favorite_border_rounded),
                              isSelected: _currentIndex == 2,
                            ),
                          )
                        : _AnimatedNavIcon(
                            icon: const Icon(Icons.favorite_border_rounded),
                            isSelected: _currentIndex == 2,
                          ),
                    selectedIcon: favCount > 0
                        ? Badge(
                            label: PopSwitcher(
                              child: Text('$favCount', key: ValueKey(favCount)),
                            ),
                            backgroundColor: AppTheme.burgundy,
                            child: _AnimatedNavIcon(
                              icon: const Icon(Icons.favorite_rounded),
                              isSelected: _currentIndex == 2,
                            ),
                          )
                        : _AnimatedNavIcon(
                            icon: const Icon(Icons.favorite_rounded),
                            isSelected: _currentIndex == 2,
                          ),
                    label: context.loc.text('nav_favorites'),
                  ),
                  NavigationDestination(
                    icon: _AnimatedNavIcon(
                      icon: const Icon(Icons.person_outline_rounded),
                      isSelected: _currentIndex == 3,
                    ),
                    selectedIcon: _AnimatedNavIcon(
                      icon: const Icon(Icons.person_rounded),
                      isSelected: _currentIndex == 3,
                    ),
                    label: context.loc.text('nav_profile'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Subtle Fade + Minimal Slide transition view for tabs while preserving persistent state.
class _TabTransitionView extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;
  final Duration duration;

  const _TabTransitionView({
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 210),
  });

  @override
  State<_TabTransitionView> createState() => _TabTransitionViewState();
}

class _TabTransitionViewState extends State<_TabTransitionView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curvedAnimation;
  late final List<GlobalKey> _keys;

  late int _currentIndex;
  late int _previousIndex;
  double _slideDirection = 1.0;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.children.length, (_) => GlobalKey());
    _currentIndex = widget.currentIndex;
    _previousIndex = widget.currentIndex;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Motion.ease,
    );
  }

  @override
  void didUpdateWidget(covariant _TabTransitionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != _currentIndex) {
      final oldIdx = _currentIndex;
      final newIdx = widget.currentIndex;
      setState(() {
        _previousIndex = oldIdx;
        _currentIndex = newIdx;
        _slideDirection = newIdx > oldIdx ? 1.0 : -1.0;
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.children.length) {
      _keys.add(GlobalKey());
    }

    return AnimatedBuilder(
      animation: _curvedAnimation,
      builder: (context, _) {
        final progress = _curvedAnimation.value;
        final hasCompleted = _controller.isCompleted;

        return Stack(
          fit: StackFit.expand,
          children: List.generate(widget.children.length, (index) {
            final isCurrent = index == _currentIndex;
            final isPrevious = index == _previousIndex;
            final isTransitioning = !hasCompleted && (isCurrent || isPrevious);

            final bool offstage;
            final bool tickerEnabled;
            final Offset translation;
            final double opacity;
            var scale = 1.0;

            if (isCurrent && hasCompleted) {
              offstage = false;
              tickerEnabled = true;
              translation = Offset.zero;
              opacity = 1.0;
            } else if (isTransitioning) {
              offstage = false;
              tickerEnabled = true;
              // Tab baru: masuk dari samping + membesar dari 98%.
              // Tab lama: bergeser ke arah berlawanan + memudar cepat.
              if (isCurrent) {
                translation =
                    Offset(_slideDirection * 0.06 * (1.0 - progress), 0.0);
                opacity = progress.clamp(0.0, 1.0);
                scale = 0.98 + 0.02 * progress;
              } else {
                translation =
                    Offset(-_slideDirection * 0.04 * progress, 0.0);
                opacity = (1.0 - progress * 1.6).clamp(0.0, 1.0);
                scale = 1.0 - 0.015 * progress;
              }
            } else {
              offstage = true;
              tickerEnabled = false;
              translation = Offset.zero;
              opacity = 0.0;
            }

            return Offstage(
              offstage: offstage,
              child: TickerMode(
                enabled: tickerEnabled,
                // Hanya tab yang tampil yang ikut animasi Hero.
                child: HeroMode(
                  enabled: isCurrent,
                  child: FractionalTranslation(
                    translation: translation,
                    child: Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: opacity,
                        child: KeyedSubtree(
                          key: _keys[index],
                          child: widget.children[index],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Ikon NavigationBar: memantul (spring) + sedikit melompat saat dipilih.
class _AnimatedNavIcon extends StatefulWidget {
  final Widget icon;
  final bool isSelected;

  const _AnimatedNavIcon({
    required this.icon,
    required this.isSelected,
  });

  @override
  State<_AnimatedNavIcon> createState() => _AnimatedNavIconState();
}

class _AnimatedNavIconState extends State<_AnimatedNavIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  @override
  void didUpdateWidget(_AnimatedNavIcon old) {
    super.didUpdateWidget(old);
    if (!old.isSelected && widget.isSelected && Motion.enabled(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.icon,
      builder: (_, child) {
        final t = _c.value;
        // Pop: 0.82 -> 1.0 dengan overshoot; lompat 3px lalu kembali.
        final pop = 0.82 + 0.18 * Motion.spring.transform(t);
        final hop = -3 * (1 - (2 * t - 1) * (2 * t - 1)).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, hop),
          child: AnimatedScale(
            scale: widget.isSelected ? pop : 0.94,
            duration: const Duration(milliseconds: 240),
            curve: Motion.ease,
            child: child,
          ),
        );
      },
    );
  }
}
