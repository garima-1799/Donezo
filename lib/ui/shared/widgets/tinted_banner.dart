import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// Soft green banner: [leading] + title + message (+ optional [trailing]).
/// Used for the progress banner and the "Mindful Pacing" tip.
class TintedBanner extends StatelessWidget {
  const TintedBanner({
    super.key,
    required this.leading,
    required this.title,
    required this.message,
    this.trailing,
    this.color = kBannerBg,
    this.radius = 18,
    this.titleSize = 18,
    this.titleColor = kTextDark,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final Widget leading;
  final String title;
  final String message;
  final Widget? trailing;
  final Color color;
  final double radius;
  final double titleSize;
  final Color titleColor;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          leading,
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: kTextMuted,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}
