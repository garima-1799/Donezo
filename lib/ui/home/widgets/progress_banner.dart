import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../shared/widgets/widgets.dart';

class ProgressBanner extends StatelessWidget {
  const ProgressBanner({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    return TintedBanner(
      leading: ProgressRing(progress: progress),
      title: 'Steady rhythm today',
      message: '$done of $total scheduled tasks done',
      trailing: const Icon(Icons.eco, color: kGreen),
    );
  }
}
