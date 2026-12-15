import 'package:flutter/material.dart';

import '../widgets/motion.dart';

/// Transisi halaman "Premium" bergaya iOS, berlapis:
/// - Primer: halaman baru meluncur dari kanan (28% lebar) + fade, kurva
///   deselerasi panjang [Motion.ease].
/// - Sekunder: halaman di bawahnya mundur ke kiri, mengecil ke 96% dan
///   meredup, memberi kesan kedalaman.
/// Push 460 ms, pop 340 ms (masuk lebih lama dari keluar).
Widget _premiumTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (!Motion.enabled(context)) return child;

  final primary = CurvedAnimation(
    parent: animation,
    curve: Motion.ease,
    reverseCurve: Curves.easeInCubic,
  );
  final secondary = CurvedAnimation(
    parent: secondaryAnimation,
    curve: Motion.ease,
    reverseCurve: Curves.easeOutCubic,
  );

  return AnimatedBuilder(
    animation: Listenable.merge([primary, secondary]),
    child: child,
    builder: (context, child) {
      final p = primary.value;
      final s = secondary.value;
      final width = MediaQuery.sizeOf(context).width;
      final dx = width * (0.28 * (1 - p) - 0.08 * s);
      final dim = 0.28 * s;
      return Transform.translate(
        offset: Offset(dx, 0),
        child: Transform.scale(
          scale: 1 - 0.04 * s,
          child: Opacity(
            opacity: Curves.easeOut.transform(p.clamp(0.0, 1.0)),
            child: dim > 0.001
                ? DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: dim),
                    ),
                    child: child,
                  )
                : child,
          ),
        ),
      );
    },
  );
}

class AppPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  AppPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: const Duration(milliseconds: 460),
          reverseTransitionDuration: const Duration(milliseconds: 340),
          transitionsBuilder: _premiumTransition,
        );
}

/// PageTransitionsBuilder untuk ThemeData.pageTransitionsTheme.
class PremiumPageTransitionsBuilder extends PageTransitionsBuilder {
  const PremiumPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 340);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _premiumTransition(context, animation, secondaryAnimation, child);
}
