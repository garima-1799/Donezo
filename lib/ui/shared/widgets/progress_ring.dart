import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// Circular progress (0.0 - 1.0) with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 56,
    this.strokeWidth = 5,
  });

  final double progress;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              backgroundColor: const Color(0xFFCFD8CF),
              valueColor: const AlwaysStoppedAnimation(kGreen),
            ),
          ),
          Text(
            '${(value * 100).round()}%',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
