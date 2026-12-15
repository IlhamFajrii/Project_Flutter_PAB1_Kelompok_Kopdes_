import 'package:flutter/material.dart';
import '../../app/localization.dart';

class NullableValueText extends StatelessWidget {
  final dynamic value;
  final TextStyle? style;
  final TextStyle? fallbackStyle;
  final String? suffix;
  final String? prefix;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const NullableValueText({
    super.key,
    required this.value,
    this.style,
    this.fallbackStyle,
    this.suffix,
    this.prefix,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = value != null && value.toString().trim().isNotEmpty;

    if (!isAvailable) {
      final fallbackText = context.loc.text('data_not_available');
      return Text(
        fallbackText,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        style: fallbackStyle ??
            TextStyle(
              fontStyle: FontStyle.italic,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
              fontSize: style?.fontSize ?? 14,
            ),
      );
    }

    final displayText =
        '${prefix ?? ''}${value.toString()}${suffix ?? ''}';

    return Text(
      displayText,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: style ??
          TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 14,
          ),
    );
  }
}

