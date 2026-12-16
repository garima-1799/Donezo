
import 'package:Donezo/data/models/task.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../home/home_view_model.dart';

class DailyTaskDetailsPage extends StatelessWidget {
  const DailyTaskDetailsPage({
    super.key,
    required this.date,
  });

  final DateTime date;

  String get formattedDate {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _shareTasks(
      BuildContext context,
      List<Task> tasks,
      ) async {
    if (tasks.isEmpty) return;

    final buffer = StringBuffer();


    buffer.writeln('My Tasks - $formattedDate');
    buffer.writeln('');
    buffer.writeln(
      'Progress: ${tasks.where((task) => task.done).length}/${tasks.length} completed',
    );
    buffer.writeln('');

    for (final task in tasks) {
      final status = task.done ? '✅' : '⬜';

      buffer.writeln(
        '$status ${task.title} - ${task.time.format(context)}',
      );

      if (task.description.isNotEmpty) {
        buffer.writeln('   ${task.description}');
      }
    }

    buffer.writeln('');
    buffer.writeln('Shared from my productivity app.');

    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: 'My Tasks - $formattedDate',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final tasks = vm.tasksForDate(date);

    final total = tasks.length;
    final completed = tasks.where((t) => t.done).length;
    final remaining = total - completed;

    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        title: const Text('Daily Tasks'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            formattedDate,
            style: const TextStyle(
              fontSize: 14,
              color: kTextMuted,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Progress',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: kTextDark,
                  ),
                ),

                TextButton.icon(
                  onPressed: tasks.isEmpty
                      ? null
                      : () => _shareTasks(context, tasks),
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 18,
                  ),
                  label: const Text('Share'),
                  style: TextButton.styleFrom(
                    foregroundColor: kGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                  ),
                ),
              ],
            ),

                const SizedBox(height: 12),

                Text(
                  '$completed / $total',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: kGreen,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '$remaining tasks remaining',
                  style: const TextStyle(
                    color: kTextMuted,
                  ),
                ),

                const SizedBox(height: 16),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: kBannerBg,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      kGreen,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${(progress * 100).round()}% completed',
                  style: const TextStyle(
                    color: kGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'All Tasks',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: kTextDark,
            ),
          ),

          const SizedBox(height: 12),

          if (tasks.isEmpty)
            const Center(
              child: Text('No tasks available for this date'),
            )
          else
            ...tasks.map((task) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: CheckboxListTile(
                  value: task.done,
                  activeColor: kGreen,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (_) => vm.toggleTask(task.id),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: task.done
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.done
                          ? kTextMuted
                          : kTextDark,
                    ),
                  ),
                  subtitle: Text(
                    task.time.format(context),
                    style: const TextStyle(
                      fontSize: 12,
                      color: kTextMuted,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}


