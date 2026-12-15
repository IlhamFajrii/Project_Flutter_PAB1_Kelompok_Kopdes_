import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'motion.dart';

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.eyebrow,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Reveal(
      child: Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0x30C4A46A) : AppTheme.line,
              width: 1,
            ),
            bottom: BorderSide(
              color: isDark ? const Color(0x30C4A46A) : AppTheme.line,
              width: 1,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gold ring emblem + halo ambient yang "bernapas"
            BreathingHalo(
              color: AppTheme.gold,
              size: 72,
              child: Reveal(
              index: 1,
              distance: 0,
              child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold, width: 1.2),
                color: isDark
                    ? AppTheme.gold.withAlpha(20)
                    : AppTheme.gold.withAlpha(15),
              ),
              child: Icon(
                icon,
                size: 32,
                color: isDark ? AppTheme.gold : AppTheme.burgundy,
              ),
            ),
            ),
            ),
            const SizedBox(height: 24),

            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                style: AppTheme.eyebrow(
                  color: isDark ? AppTheme.gold : AppTheme.burgundy,
                ),
              ),
              const SizedBox(height: 8),
            ],

            Reveal(index: 2, blur: true, child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.serifFont,
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.cream : AppTheme.obsidian,
                height: 1.2,
              ),
            )),
            const SizedBox(height: 12),

            Reveal(index: 3, child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.serifFont,
                fontSize: 14.5,
                height: 1.6,
                color: AppTheme.taupe,
              ),
            )),

            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 28),
              Reveal(index: 4, child: Pressable(scale: 0.95, child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppTheme.gold : AppTheme.burgundy,
                  foregroundColor: isDark ? AppTheme.obsidian : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 16),
                  ],
                ),
              ))),
            ],
          ],
        ),
      ),
    ),
    ),
    );
  }
}
