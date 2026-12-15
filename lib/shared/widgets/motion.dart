import 'package:flutter/material.dart';

/// Fade + slide-up saat widget pertama kali muncul. [index] memberi jeda
/// bertahap (stagger). Di list lazy, item juga muncul bertahap saat di-scroll.
/// Dimatikan otomatis jika pengguna mengaktifkan "reduce motion".
class Reveal extends StatelessWidget {
  final Widget child;
  final int index;

  const Reveal({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final delay = 70 * index.clamp(0, 6);
    final total = 450 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
    );
  }
}

/// Idle animation: kilau (shimmer) menyapu [child] dari kiri ke kanan, lalu
/// jeda sebelum mengulang. [child] harus teks berwarna [base]; warnanya diganti
/// gradient. Dimatikan otomatis jika pengguna mengaktifkan "reduce motion".
class IdleShimmer extends StatefulWidget {
  final Widget child;
  final Color base;
  final Color highlight;

  const IdleShimmer({
    super.key,
    required this.child,
    required this.base,
    required this.highlight,
  });

  @override
  State<IdleShimmer> createState() => _IdleShimmerState();
}

class _IdleShimmerState extends State<IdleShimmer>
    with SingleTickerProviderStateMixin {
  // Satu siklus 5,5 dtk: sapuan ~2 dtk (36%), sisanya jeda.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5500),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      // Tanpa animasi, teks tetap harus berwarna base (child hanya mask putih).
      return ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (b) =>
            LinearGradient(colors: [widget.base, widget.base]).createShader(b),
        child: widget.child,
      );
    }

    final sweep = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.36, curve: Curves.easeInOutSine),
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: sweep,
        child: widget.child,
        builder: (_, child) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [widget.base, widget.highlight, widget.base],
            stops: const [0.35, 0.5, 0.65],
            transform: _Slide(-1 + 2 * sweep.value),
          ).createShader(bounds),
          child: child,
        ),
      ),
    );
  }
}

class _Slide extends GradientTransform {
  final double percent; // -1..1 dari lebar bounds
  const _Slide(this.percent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * percent, 0, 0);
}

/// Menciut sedikit saat disentuh. Memakai Listener, jadi tidak mengganggu
/// tap/scroll di dalamnya; dilepas otomatis begitu jari mulai menggeser (scroll).
class Pressable extends StatefulWidget {
  final Widget child;
  final double scale;

  const Pressable({super.key, required this.child, this.scale = 0.98});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  Offset _start = Offset.zero;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (e) {
        _start = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        if ((e.position - _start).distance > 10) _set(false);
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: animate && _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Ikon yang "pop" saat berganti (mis. favorit on/off).
class PopSwitcher extends StatelessWidget {
  final Widget child; // wajib punya key yang berubah saat state berubah

  const PopSwitcher({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.elasticOut,
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: child,
      );
}
