import 'package:flutter/material.dart';

import '../../models/car.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/car_image_view.dart';
import '../../shared/widgets/wordmark.dart';

class GalleryScreen extends StatefulWidget {
  final Car car;
  final int initialIndex;

  const GalleryScreen({super.key, required this.car, this.initialIndex = 0});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late PageController _pageController;
  late int _currentIndex;
  bool _isFullscreen = false;

  final _labels = const ['Front', 'Side Profile', 'Rear', 'Interior'];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.car.allImages;
    final totalImages = images.isEmpty ? 1 : images.length;
    final currentLabel = _currentIndex < _labels.length
        ? _labels[_currentIndex]
        : 'View ${_currentIndex + 1}';

    return Scaffold(
      backgroundColor: AppTheme.obsidian,
      body: SafeArea(
        child: Stack(
          children: [
            // Main Zoomable Swipe View
            GestureDetector(
              onTap: () {
                setState(() {
                  _isFullscreen = !_isFullscreen;
                });
              },
              child: PageView.builder(
                controller: _pageController,
                itemCount: totalImages,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final imgPath = images.isNotEmpty ? images[index] : null;

                  return Center(
                    child: InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 3.5,
                      child: CarImageView(
                        imagePath: imgPath,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        cacheWidth: 1920,
                        semanticLabel: '${widget.car.name} foto ${index + 1}',
                      ),
                    ),
                  );
                },
              ),
            ),

            // Top Bar Overlay (hidden in full-screen)
            if (!_isFullscreen)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xE0171110), Colors.transparent],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const ClassiqueWordmark(inverse: true),
                      const SizedBox(width: 8),
                      // Car Name + Photo counter (required by tests)
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.car.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: AppTheme.serifFont,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              context.loc.text('gallery_photo_counter', {
                                'current': '${_currentIndex + 1}',
                                'total': '$totalImages',
                              }),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.gold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Circular Close Button with accessible >=48dp touch target
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withAlpha(120),
                          border: Border.all(
                            color: Colors.white.withAlpha(80),
                            width: 0.8,
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: context.loc.text('close'),
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Bottom Caption & Thumbnail Bar
            if (!_isFullscreen)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xF0171110), Colors.transparent],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Caption: 01 Front / 04
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${_currentIndex + 1}'.padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.gold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currentLabel,
                            style: const TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '/ ${'$totalImages'.padLeft(2, '0')}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.taupe,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Thumbnails Row
                      if (images.length > 1)
                        SizedBox(
                          height: 56,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final isSelected = index == _currentIndex;

                              return GestureDetector(
                                onTap: () {
                                  _pageController.animateToPage(
                                    index,
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 72,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: isSelected
                                            ? AppTheme.gold
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 200),
                                    opacity: isSelected ? 1.0 : 0.55,
                                    child: CarImageView(
                                      imagePath: images[index],
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
