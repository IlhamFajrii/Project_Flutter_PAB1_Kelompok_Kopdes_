import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Token motion aplikasi (personality "Premium", ala Apple).
///
/// Satu kurva tanda tangan untuk ~80% animasi, tiga durasi, dan satu pola
/// masuk (fade + naik + sedikit membesar).
abstract final class Motion {
  /// Kurva tanda tangan: deselerasi panjang, mendarat sangat lembut
  /// (mendekati spring iOS tanpa overshoot).
  static const Curve ease = Cubic(0.22, 1, 0.36, 1);

  /// Untuk keluar: mulai pelan, pergi cepat.
  static const Curve exit = Cubic(0.4, 0, 1, 1);

  /// Pantulan kecil untuk umpan balik (tombol, ikon). Overshoot ~8%.
  static const Curve spring = Cubic(0.34, 1.36, 0.64, 1);

  /// Ambient / loop: mulus di kedua ujung.
  static const Curve breathe = Curves.easeInOutSine;

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 720);

  static final bool _isTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Animasi transisi/umpan balik boleh jalan (hormati "reduce motion").
  static bool enabled(BuildContext context) =>
      !MediaQuery.disableAnimationsOf(context);

  /// Animasi ambient yang berulang tanpa henti. Dimatikan saat "reduce motion"
  /// dan saat widget test (agar `pumpAndSettle` bisa selesai).
  static bool ambient(BuildContext context) => !_isTest && enabled(context);

  /// Getar halus untuk aksi penting (favorit, bandingkan).
  static void haptic() => HapticFeedback.lightImpact();
}

/// Fade + naik + sedikit membesar saat widget pertama kali muncul. [index]
/// memberi jeda bertahap (stagger). [blur] menambahkan efek fokus (blur ->
/// tajam) untuk judul besar. Dimatikan otomatis saat "reduce motion".
class Reveal extends StatelessWidget {
  final Widget child;
  final int index;
  final bool blur;
  final double distance;
  final Duration delay;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.blur = false,
    this.distance = 28,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) return child;

    final delayMs = delay.inMilliseconds + 70 * index.clamp(0, 6);
    const runMs = 640;
    final total = runMs + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Motion.ease),
      child: child,
      builder: (_, t, child) =>
          _revealFrame(t, child!, distance: distance, blur: blur),
    );
  }
}

Widget _revealFrame(double t, Widget child,
    {double distance = 28, bool blur = false}) {
  // Struktur tree sengaja sama di setiap frame (termasuk t = 1): kalau berubah,
  // seluruh subtree di-unmount & dibangun ulang saat animasi selesai.
  // Di t = 1 Opacity tidak membuat layer dan transform-nya identitas.
  Widget w = Transform.translate(
    offset: Offset(0, distance * (1 - t)),
    child: Transform.scale(scale: 0.965 + 0.035 * t, child: child),
  );
  if (blur) {
    final s = 8 * (1 - t);
    w = ImageFiltered(
      enabled: t < 0.98,
      imageFilter: ImageFilter.blur(sigmaX: s, sigmaY: s),
      child: w,
    );
  }
  return Opacity(opacity: t.clamp(0.0, 1.0), child: w);
}

/// Seperti [Reveal], tetapi baru diputar saat widget masuk ke viewport
/// (gaya halaman produk Apple). Anak bisa memakai [RevealItem] untuk
/// muncul bertahap mengikuti grup ini.
class ScrollReveal extends StatefulWidget {
  final Widget child;
  final bool blur;

  const ScrollReveal({super.key, required this.child, this.blur = false});

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final CurvedAnimation _anim = CurvedAnimation(parent: _c, curve: Motion.ease);
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.enabled(context)) {
      _c.value = 1;
      return;
    }
    if (_c.status != AnimationStatus.dismissed) return;
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _position) {
      _position?.removeListener(_check);
      _position = p?..addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted || _c.status != AnimationStatus.dismissed) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    if (top < screen * 0.92) {
      _position?.removeListener(_check);
      _position = null;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _anim.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _RevealScope(
      animation: _c,
      child: AnimatedBuilder(
        animation: _anim,
        child: widget.child,
        builder: (_, child) => _revealFrame(_anim.value, child!, blur: widget.blur),
      ),
    );
  }
}

class _RevealScope extends InheritedWidget {
  final Animation<double> animation;
  const _RevealScope({required this.animation, required super.child});

  @override
  bool updateShouldNotify(_RevealScope old) => old.animation != animation;
}

/// Anak dari [ScrollReveal] yang muncul bertahap (stagger) mengikuti grupnya.
/// Di luar [ScrollReveal] berperilaku seperti [Reveal].
class RevealItem extends StatelessWidget {
  final Widget child;
  final int index;

  const RevealItem({super.key, required this.child, required this.index});

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_RevealScope>();
    if (scope == null) return Reveal(index: index, child: child);
    if (!Motion.enabled(context)) return child;
    final start = (0.12 + 0.06 * index).clamp(0.0, 0.6);
    final a = scope.animation.drive(CurveTween(
      curve: Interval(start, math.min(1, start + 0.5), curve: Motion.ease),
    ));
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (_, child) => _revealFrame(a.value, child!, distance: 14),
    );
  }
}

/// Parallax terikat scroll: [child] bergeser lebih lambat dari scroll, seolah
/// berada di kedalaman. Dihitung saat paint, jadi tanpa rebuild per frame.
/// [child] diperbesar sedikit agar tepinya tidak terlihat saat bergeser.
class Parallax extends StatelessWidget {
  final Widget child;
  final double factor;

  const Parallax({super.key, required this.child, this.factor = 0.12});

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null || !Motion.enabled(context)) return child;
    final scale = 1 + factor * 1.6;
    return ClipRect(
      child: _ParallaxBox(
        scrollable: scrollable,
        factor: factor,
        overscan: (scale - 1) / 2,
        child: RepaintBoundary(
          child: Transform.scale(scale: scale, child: child),
        ),
      ),
    );
  }
}

class _ParallaxBox extends SingleChildRenderObjectWidget {
  final ScrollableState scrollable;
  final double factor;
  final double overscan;

  const _ParallaxBox({
    required this.scrollable,
    required this.factor,
    required this.overscan,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderParallax(scrollable, factor, overscan);

  @override
  void updateRenderObject(BuildContext context, _RenderParallax r) {
    r
      ..scrollable = scrollable
      ..factor = factor
      ..overscan = overscan;
  }
}

class _RenderParallax extends RenderProxyBox {
  _RenderParallax(this._scrollable, this.factor, this.overscan);

  ScrollableState _scrollable;
  double factor;
  double overscan;

  set scrollable(ScrollableState v) {
    if (v == _scrollable) return;
    if (attached) _scrollable.position.removeListener(markNeedsPaint);
    _scrollable = v;
    if (attached) _scrollable.position.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scrollable.position.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _scrollable.position.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final viewport = _scrollable.context.findRenderObject();
    var dy = 0.0;
    if (viewport is RenderBox && viewport.hasSize) {
      final pos = localToGlobal(Offset.zero, ancestor: viewport);
      final delta = pos.dy + size.height / 2 - viewport.size.height / 2;
      final max = size.height * overscan;
      dy = (-delta * factor).clamp(-max, max);
    }
    super.paint(context, offset + Offset(0, dy));
  }
}

/// Ambient "Ken Burns": gambar perlahan membesar lalu kembali, sangat pelan.
class KenBurns extends StatefulWidget {
  final Widget child;
  final double zoom;
  final Duration period;

  const KenBurns({
    super.key,
    required this.child,
    this.zoom = 0.08,
    this.period = const Duration(seconds: 16),
  });

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period);
  late final Animation<double> _scale = _c
      .drive(CurveTween(curve: Motion.breathe))
      .drive(Tween(begin: 1.0, end: 1 + widget.zoom));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.ambient(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      alignment: const Alignment(0.2, -0.1),
      child: RepaintBoundary(child: widget.child),
    );
  }
}

/// Ambient "bernapas": cincin yang mengembang & memudar berulang di belakang
/// [child] (mis. emblem empty state).
class BreathingHalo extends StatefulWidget {
  final Widget child;
  final Color color;
  final double size;

  const BreathingHalo({
    super.key,
    required this.child,
    required this.color,
    required this.size,
  });

  @override
  State<BreathingHalo> createState() => _BreathingHaloState();
}

class _BreathingHaloState extends State<BreathingHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.ambient(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (_c.isAnimating)
          for (final phase in const [0.0, 0.5])
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final t = (_c.value + phase) % 1;
                final e = Curves.easeOutCubic.transform(t);
                return IgnorePointer(
                  child: Transform.scale(
                    scale: 1 + 0.55 * e,
                    child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.color.withValues(alpha: 0.45 * (1 - t)),
                        width: 1,
                      ),
                    ),
                  ),
                  ),
                );
              },
            ),
        widget.child,
      ],
    );
  }
}

/// Angka yang menghitung naik dari [from] ke [value] saat muncul.
class CountUp extends StatelessWidget {
  final int value;
  final int? from;
  final TextStyle? style;
  final Duration duration;

  const CountUp({
    super.key,
    required this.value,
    this.from,
    this.style,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) return Text('$value', style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: (from ?? 0).toDouble(), end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutQuart,
      builder: (_, v, _) => Text(
        '${v.round()}',
        style: style?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Angka yang "bergulir" naik/turun saat nilainya berubah (gaya odometer iOS).
class RollingNumber extends StatefulWidget {
  final int value;
  final TextStyle? style;

  /// Panjang minimum (dipad dengan nol di kiri), mis. 2 -> "03".
  final int pad;

  const RollingNumber({super.key, required this.value, this.style, this.pad = 0});

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  bool _up = true;

  @override
  void didUpdateWidget(RollingNumber old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _up = widget.value > old.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dir = _up ? 1.0 : -1.0;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: Motion.standard,
        switchInCurve: Motion.ease,
        switchOutCurve: Motion.exit,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, a) {
          final incoming = child.key == ValueKey(widget.value);
          final begin = Offset(0, incoming ? 0.9 * dir : -0.9 * dir);
          return FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: begin, end: Offset.zero).animate(a),
              child: child,
            ),
          );
        },
        child: Text(
          '${widget.value}'.padLeft(widget.pad, '0'),
          key: ValueKey(widget.value),
          style: widget.style,
        ),
      ),
    );
  }
}

/// Idle animation: kilau (shimmer) menyapu [child] dari kiri ke kanan, lalu
/// jeda sebelum mengulang. [child] harus teks berwarna putih (mask); warnanya
/// diganti gradient. Hanya jalan bila animasi ambient diizinkan.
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
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.ambient(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Motion.ambient(context)) {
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

/// Menciut saat disentuh lalu memantul lembut saat dilepas (spring). Memakai
/// Listener, jadi tidak mengganggu tap/scroll di dalamnya; dilepas otomatis
/// begitu jari mulai menggeser (scroll).
class Pressable extends StatefulWidget {
  final Widget child;
  final double scale;

  const Pressable({super.key, required this.child, this.scale = 0.975});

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
    final animate = Motion.enabled(context);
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
        // Tekan: cepat & tegas. Lepas: lebih lama dengan pantulan kecil.
        duration: _down
            ? const Duration(milliseconds: 110)
            : const Duration(milliseconds: 420),
        curve: _down ? Curves.easeOut : Motion.spring,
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
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 160),
        // Kurva diterapkan di dalam: spring melewati 1.0, jadi tidak boleh
        // diteruskan ke Interval/opacity.
        transitionBuilder: (c, a) => FadeTransition(
          opacity: a.drive(CurveTween(curve: const Interval(0, 0.5))),
          child: ScaleTransition(
            scale: a
                .drive(CurveTween(curve: Motion.spring))
                .drive(Tween(begin: 0.4, end: 1.0)),
            child: c,
          ),
        ),
        child: child,
      );
}

/// Ledakan cincin halus di belakang [child] tiap kali [active] berubah
/// false -> true (mis. saat menambahkan favorit).
class LikeBurst extends StatefulWidget {
  final bool active;
  final Color color;
  final Widget child;

  const LikeBurst({
    super.key,
    required this.active,
    required this.color,
    required this.child,
  });

  @override
  State<LikeBurst> createState() => _LikeBurstState();
}

class _LikeBurstState extends State<LikeBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 620));

  @override
  void didUpdateWidget(LikeBurst old) {
    super.didUpdateWidget(old);
    if (!old.active && widget.active && Motion.enabled(context)) {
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
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            if (!_c.isAnimating) return const SizedBox.shrink();
            final t = Curves.easeOutCubic.transform(_c.value);
            // Mengikuti ukuran ikon: tidak pernah mengubah layout.
            return Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _BurstPainter(t, widget.color)),
              ),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  final Color color;
  _BurstPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 * (0.8 + 0.9 * t);
    final fade = (1 - t).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * fade + 0.3
        ..color = color.withValues(alpha: 0.7 * fade),
    );
    // Delapan percikan kecil.
    final dot = Paint()..color = color.withValues(alpha: fade);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * (r * 1.08),
        2.0 * fade,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.color != color;
}

/// Garis yang terbentang dari kiri saat muncul (aksen emas editorial).
class GrowLine extends StatelessWidget {
  final Color color;
  final double height;

  const GrowLine({super.key, required this.color, this.height = 1});

  @override
  Widget build(BuildContext context) {
    final line = Container(height: height, color: color);
    if (!Motion.enabled(context)) return line;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: const Interval(0.25, 1, curve: Motion.ease),
      child: line,
      builder: (_, t, child) => Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(widthFactor: t, child: child),
      ),
    );
  }
}
