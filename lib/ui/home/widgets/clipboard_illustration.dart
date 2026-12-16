import 'package:flutter/material.dart';

import '../../../core/theme.dart';

class ClipboardIllustration extends StatelessWidget {
  const ClipboardIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    const light = Color(0xFFCDE5CD);
    Widget row() => Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFC9CEC9), width: 2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(height: 3, color: const Color(0xFFE3E7E3)),
            ),
          ],
        );

    return SizedBox(
      width: 200,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // soft glow
          Container(
            width: 190,
            height: 190,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x33A8D5A8), Color(0x00FFFFFF)],
              ),
            ),
          ),
          // clipboard body
          Container(
            width: 104,
            height: 132,
            padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: light, width: 2),
            ),
            child: Column(
              children: [row(), const SizedBox(height: 12), row()],
            ),
          ),
          // clip
          Positioned(
            top: 22,
            child: Container(
              width: 50,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFE3E7E3),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          // check badge
          Positioned(
            bottom: 38,
            right: 56,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: kGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
          ),
          // sparkles
          const Positioned(
            top: 30,
            right: 36,
            child: Icon(Icons.auto_awesome, size: 20, color: Color(0xFF7FC47F)),
          ),
          const Positioned(
            bottom: 52,
            left: 30,
            child: Icon(Icons.auto_awesome, size: 16, color: Color(0xFF6E9C6E)),
          ),
        ],
      ),
    );
  }
}
