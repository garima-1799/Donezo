import 'package:flutter/material.dart';

import '../../../core/theme.dart';

class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: kGreen),
          const SizedBox(height: 12),
          Text(
            '$label screen coming next',
            style: const TextStyle(fontSize: 18, color: kTextMuted),
          ),
        ],
      ),
    );
  }
}
