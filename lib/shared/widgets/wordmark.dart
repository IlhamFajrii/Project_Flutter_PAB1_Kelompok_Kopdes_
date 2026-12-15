import 'package:flutter/material.dart';
import '../../app/theme.dart';

class ClassiqueWordmark extends StatelessWidget {
  final bool inverse;
  final VoidCallback? onTap;

  const ClassiqueWordmark({
    super.key,
    this.inverse = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = inverse
        ? AppTheme.cream
        : (Theme.of(context).brightness == Brightness.dark
            ? AppTheme.cream
            : AppTheme.obsidian);

    final tagColor = inverse ? AppTheme.gold : AppTheme.taupe;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'CLASSIQUE',
            style: TextStyle(
              fontFamily: AppTheme.serifFont,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: 5.0,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'THE ART OF TIMELESS AUTOMOBILES',
            style: TextStyle(
              fontSize: 6.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
              color: tagColor,
            ),
          ),
        ],
      ),
    );
  }
}

