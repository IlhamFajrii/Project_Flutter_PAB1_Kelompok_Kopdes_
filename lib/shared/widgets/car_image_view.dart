import 'package:flutter/material.dart';

class CarImageView extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final int? cacheHeight;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  const CarImageView({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
  });

  static const String defaultPlaceholder =
      'assets/images/placeholders/car_placeholder.png';

  @override
  Widget build(BuildContext context) {
    final effectivePath = (imagePath != null && imagePath!.trim().isNotEmpty)
        ? imagePath!
        : defaultPlaceholder;

    // Optimize mobile memory by limiting decoded image resolution
    int? effectiveCacheWidth = cacheWidth;
    int? effectiveCacheHeight = cacheHeight;

    if (effectiveCacheWidth == null && effectiveCacheHeight == null) {
      if (width != null && width!.isFinite && width! > 0) {
        effectiveCacheWidth = (width! * 2.0).clamp(80.0, 1080.0).round();
      } else if (height != null && height!.isFinite && height! > 0) {
        effectiveCacheHeight = (height! * 2.0).clamp(80.0, 1080.0).round();
      } else {
        // Crucial mobile APK memory optimization:
        // Capping unconstrained cards/banners to 800px width stops Flutter from decoding
        // full 3840x2160 (33 MB per car) into mobile device RAM.
        effectiveCacheWidth = 800;
      }
    }

    Widget imageWidget = Image.asset(
      effectivePath,
      width: width,
      height: height,
      cacheWidth: effectiveCacheWidth,
      cacheHeight: effectiveCacheHeight,
      fit: fit,
      filterQuality: FilterQuality.low,
      semanticLabel: semanticLabel ?? 'Foto kendaraan klasik',
      errorBuilder: (context, error, stackTrace) {
        return _buildFallback(context);
      },
    );

    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildFallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxHeight < 65 || constraints.maxWidth < 65;
          if (isSmall) {
            return Center(
              child: Icon(
                Icons.directions_car_outlined,
                size: (constraints.maxHeight * 0.5).clamp(14.0, 24.0),
                color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
              ),
            );
          }
          return Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 32,
                    color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Aset Foto Lokal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurface.withAlpha(140),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
