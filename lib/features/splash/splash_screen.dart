import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/wordmark.dart';

/// Easing "Premium" (motion-design): halus di kedua ujung, tanpa overshoot.
const _premium = Cubic(0.4, 0, 0.2, 1);

/// Menampilkan [SplashScreen] sekali saat app dibuka, lalu cross-fade ke [child].
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    // "Zoom-through" ala Apple: splash membesar & memudar seolah kamera
    // menembus logo, aplikasi muncul dari 94% ke 100%.
    // Animasi child keluar berjalan mundur (1 -> 0).
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 750),
      switchInCurve: const Cubic(0.22, 1, 0.36, 1),
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final isSplash = child.key == const ValueKey('splash');
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: isSplash ? 1.18 : 0.94, end: 1)
                .animate(animation),
            child: child,
          ),
        );
      },
      child: _done
          ? KeyedSubtree(key: const ValueKey('home'), child: widget.child)
          : SplashScreen(
              key: const ValueKey('splash'),
              onFinished: () => setState(() => _done = true),
            ),
    );
  }
}

/// Splash bermotion "Premium": mobil pada logo meluncur masuk, lampu depan
/// menyala, garis jalan terbentang, lalu wordmark CLASSIQUE muncul.
class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 2600);
  static const _hold = Duration(milliseconds: 500);

  late final AnimationController _c =
      AnimationController(vsync: this, duration: _total);

  Animation<double> _iv(double a, double b, [Curve curve = _premium]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  late final _car = _iv(0.0, 0.40, Curves.easeOutCubic);
  late final _road = _iv(0.12, 0.45);
  late final _glow = _iv(0.38, 0.58, Curves.easeInOut);
  late final _title = _iv(0.45, 0.78);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Aksesibilitas: tanpa animasi bila sistem meminta reduce motion.
    if (MediaQuery.disableAnimationsOf(context)) _c.value = 1;
    _c.forward().whenComplete(() async {
      await Future<void>.delayed(_hold);
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Luminans logo -> alpha: latar krem & piksel transparan -> hilang, siluet -> [color].
  static ColorFilter _silhouette(Color c) => ColorFilter.matrix(<double>[
        0, 0, 0, 0, c.r * 255,
        0, 0, 0, 0, c.g * 255,
        0, 0, 0, 0, c.b * 255,
        -0.404, -1.359, -0.137, 1.64, 0,
      ]);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.gold : AppTheme.burgundy;
    final width = MediaQuery.sizeOf(context).width;
    final carWidth = (width * 0.78).clamp(220.0, 420.0);
    final carHeight = carWidth * 0.34; // crop area mobil pada logo 1:1

    return Scaffold(
      body: Semantics(
        label: 'Classique',
        child: DotGridBackground(
          child: Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: carWidth,
                      height: carHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Primer: mobil meluncur dari kiri (<1/3 layar) + fade.
                          Opacity(
                            opacity: _car.value,
                            child: Transform.translate(
                              offset: Offset(-carWidth * 0.25 * (1 - _car.value), 0),
                              child: ClipRect(
                                child: OverflowBox(
                                  maxWidth: carWidth,
                                  maxHeight: carWidth,
                                  child: ColorFiltered(
                                    colorFilter: _silhouette(accent),
                                    child: Image.asset(
                                      'assets/images/app_icon.png',
                                      width: carWidth,
                                      height: carWidth,
                                      fit: BoxFit.fill,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Sekunder: dua lampu depan menyala lalu meredup.
                          for (final x in const [0.18, 0.72])
                            Align(
                              alignment: Alignment(x, 0.07),
                              child: Opacity(
                                opacity: (_glow.value < .5
                                        ? _glow.value * 2
                                        : 2 - _glow.value * 2) *
                                    0.9,
                                child: Container(
                                  width: carWidth * 0.16,
                                  height: carWidth * 0.16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(colors: [
                                      AppTheme.goldLight.withAlpha(200),
                                      AppTheme.gold.withAlpha(0),
                                    ]),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Ambient: garis jalan terbentang dari tengah.
                    Container(
                      width: carWidth * 0.9 * _road.value,
                      height: 1,
                      margin: const EdgeInsets.only(top: 6),
                      color: AppTheme.gold,
                    ),
                    const SizedBox(height: 28),
                    Opacity(
                      opacity: _title.value,
                      child: Transform.translate(
                        offset: Offset(0, 14 * (1 - _title.value)),
                        child: Transform.scale(
                          scale: 0.92 + 0.08 * _title.value,
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: 6 * (1 - _title.value),
                              sigmaY: 6 * (1 - _title.value),
                            ),
                            child: const ClassiqueWordmark(),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
